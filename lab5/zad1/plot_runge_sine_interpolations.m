function [node_counts, exact_runge, exact_sine, V, interpolated_runge, interpolated_sine] =...
    plot_runge_sine_interpolations()
% Generuje dwa wykresy przedstawiające interpolacje funkcji Rungego oraz
% funkcji sinusoidalnej. Funkcja zwraca:
% 1) trzy wektory wierszowe:
%    node_counts - wektor zawierający liczby węzłów, dla których wyznaczana
%                  była interpolacja wielomianowa.
%    exact_runge - wektor wierszowy wartości funkcji Rungego wyznaczonych
%                  w punktach x_fine.
%    exact_sine  - wektor wierszowy wartości funkcji sinusoidalnej wyznaczonych
%                  w punktach x_fine.
% 2) trzy tablice komórkowe (cell arrays), gdzie i-ty element odpowiada
%    i-tej wartości w node_counts:
%    V{i}                 - macierz Vandermonde'a wyznaczona dla node_counts(i) węzłów interpolacji.
%    interpolated_runge{i} - wektor wierszowy wartości wielomianu interpolującego
%                            funkcję Rungego, dla stopnia wielomianu równego node_counts(i)-1,
%                            obliczony w punktach x_fine.
%    interpolated_sine{i}  - wektor wierszowy wartości wielomianu interpolującego
%                            funkcję sinusoidalną, dla stopnia wielomianu równego node_counts(i)-1,
%                            obliczony w punktach x_fine.

% Definicje funkcji anonimowych, które będą interpolowane
% Funkcja Rungego: f(x) = 1 / (1 + 25*x^2)
runge_function = @(x) 1 ./ (1 + 25 * x.^2);
% Funkcja sinusoidalna: f(x) = sin(2*pi*x)
sine_function = @(x) sin(2 * pi * x);

% Definicja wektora x_fine: gęsta siatka 1000 punktów w przedziale [-1, 1].
% Używana do rysowania "dokładnych" krzywych funkcji oraz
% do obliczania wartości wielomianów interpolacyjnych w tych punktach.
x_fine = linspace(-1, 1, 1000);

% Obliczenie dokładnych wartości funkcji Rungego i sinusoidalnej w punktach x_fine.
% Te wartości posłużą jako referencja na wykresach.
exact_runge = runge_function(x_fine);
exact_sine = sine_function(x_fine);

% Definicja wektora node_counts.
% Zawiera liczby węzłów interpolacji, dla których będą przeprowadzane obliczenia.
% Wymagania: niepowtarzające się wartości z przedziału [2,16],
% co najmniej jedna wartość większa niż 12.
% Przykład: [3, 5, 9, 13] oznacza, że interpolacja będzie wykonana dla
% 3, 5, 9 i 13 węzłów.
node_counts = [3, 5, 9, 13]; % Zgodnie z treścią zadania, można tu podać inne wartości spełniające warunki

% Inicjalizacja tablic komórkowych (cell arrays) do przechowywania wyników.
% Każda komórka będzie przechowywać macierz lub wektor dla odpowiedniej liczby węzłów.
% Rozmiar tych tablic jest zależny od liczby elementów w node_counts.
num_interpolations = length(node_counts); % Liczba różnych interpolacji do wykonania
V = cell(1, num_interpolations);                % Komórki na macierze Vandermonde'a
interpolated_runge = cell(1, num_interpolations); % Komórki na wartości interpolowanej funkcji Rungego
interpolated_sine = cell(1, num_interpolations);  % Komórki na wartości interpolowanej funkcji sinusoidalnej

% Główna pętla obliczeniowa.
% Iteruje przez każdą liczbę węzłów zdefiniowaną w node_counts.
for i = 1:num_interpolations
    % Pobranie bieżącej liczby węzłów interpolacji.
    % Stopień wielomianu interpolacyjnego będzie równy n-1.
    n = node_counts(i);
    
    % Generowanie równomiernie rozmieszczonych węzłów interpolacji w przedziale [-1, 1].
    % Liczba węzłów jest równa n.
    x_nodes = linspace(-1, 1, n);
    
    % Obliczenie wartości funkcji Rungego w węzłach interpolacji x_nodes.
    % y_runge będzie wektorem wierszowym wartości [f(x_0), f(x_1), ..., f(x_{n-1})].
    y_runge = runge_function(x_nodes);
    % Obliczenie wartości funkcji sinusoidalnej w węzłach interpolacji x_nodes.
    % y_sine będzie wektorem wierszowym wartości [g(x_0), g(x_1), ..., g(x_{n-1})].
    y_sine = sine_function(x_nodes);
    
    % Budowa macierzy Vandermonde'a V dla bieżącego zbioru węzłów x_nodes.
    % Macierz V jest macierzą kwadratową n x n.
    % Wynik jest przechowywany w i-tej komórce tablicy V.
    V{i} = get_vandermonde_matrix(x_nodes);
    
    % Wyznaczenie współczynników wielomianu interpolacyjnego.
    % Rozwiązujemy układ równań macierzowych V*a = y', gdzie:
    % V - macierz Vandermonde'a
    % a - wektor (kolumnowy) współczynników wielomianu [a0, a1, ..., a_{n-1}]'
    % y' - wektor (kolumnowy) wartości funkcji w węzłach [y0, y1, ..., y_{n-1}]'
    % Operator '\' (mldivide) w Matlabie służy do rozwiązywania takich układów.
    % y_runge (i y_sine) jest wektorem wierszowym, więc transponujemy go (y_runge') na kolumnowy.
    coeffs_runge = V{i} \ y_runge'; % Współczynniki dla funkcji Rungego
    coeffs_sine = V{i} \ y_sine';   % Współczynniki dla funkcji sinusoidalnej
    
    % Obliczenie wartości wielomianu interpolacyjnego w punktach x_fine.
    % Funkcja polyval(P, X) oblicza wartość wielomianu o współczynnikach P w punktach X.
    % polyval oczekuje, że współczynniki P są ułożone od najwyższej potęgi do najniższej.
    % Nasze współczynniki coeffs_runge (i coeffs_sine) są wektorami kolumnowymi
    % [a0; a1; ...; a_{n-1}], czyli od potęgi najniższej (x^0) do najwyższej (x^{n-1}).
    % Dlatego:
    % 1. Transponujemy wektor współczynników na wierszowy: coeffs_runge' -> [a0, a1, ..., a_{n-1}].
    % 2. Odwracamy kolejność współczynników: flip(...) -> [a_{n-1}, ..., a1, a0].
    % Wynik jest przechowywany w i-tej komórce odpowiedniej tablicy.
    interpolated_runge{i} = polyval(flip(coeffs_runge'), x_fine);
    interpolated_sine{i} = polyval(flip(coeffs_sine'), x_fine);
end

% === SEKCJA GENEROWANIA WYKRESÓW ===
% Tworzenie nowego okna figury o określonych wymiarach i pozycji.
figure('Position', [100, 100, 900, 800]); % [left, bottom, width, height]

% Górny wykres: Interpolacja funkcji Rungego
subplot(2,1,1); % Tworzy pierwszy (górny) podwykres w układzie 2 wiersze x 1 kolumna.

% Rysowanie dokładnej funkcji Rungego.
% 'k-' oznacza czarną linię ciągłą. 'LineWidth' kontroluje grubość linii.
plot(x_fine, exact_runge, 'k-', 'LineWidth', 1.5);
hold on; % Pozwala na dodawanie kolejnych krzywych do tego samego wykresu.

% Definicja palety kolorów dla różnych krzywych interpolacji.
% lines(N) zwraca N-elementową mapę kolorów.
colors = lines(num_interpolations);

% Pętla rysująca interpolacje wielomianowe funkcji Rungego dla każdej liczby węzłów.
for i = 1:num_interpolations
    % Rysowanie i-tej interpolacji.
   
    plot(x_fine, interpolated_runge{i}, '--', 'Color', colors(i,:), 'LineWidth', 1.2);
end

% Dodawanie tytułu i etykiet osi do górnego wykresu.
title('Interpolacja wielomianowa funkcji Rungego');
xlabel('x'); % Etykieta osi X
ylabel('f(x)'); % Etykieta osi Y

% Tworzenie etykiet dla legendy.
% Pierwsza etykieta jest dla funkcji dokładnej.
% Kolejne etykiety są generowane dynamicznie, wskazując liczbę węzłów.
legend_labels = cell(1, num_interpolations + 1);
legend_labels{1} = "Funkcja Rungego (dokładna)";
for i = 1:num_interpolations
    legend_labels{i+1} = "Interpolacja, n=" + string(node_counts(i)) + " węzłów";
end
legend(legend_labels, 'Location', 'best'); % Dodaje legendę do wykresu w najlepszym możliwym miejscu.

grid on; % Włącza siatkę na wykresie.
hold off; % Wyłącza możliwość dodawania kolejnych krzywych (dobra praktyka).

% Dolny wykres: Interpolacja funkcji sinusoidalnej
subplot(2,1,2); 

% Rysowanie dokładnej funkcji sinusoidalnej.
plot(x_fine, exact_sine, 'k-', 'LineWidth', 1.5);
hold on;

% Pętla rysująca interpolacje wielomianowe funkcji sinusoidalnej.
% Używamy tych samych kolorów, co dla funkcji Rungego.
for i = 1:num_interpolations
    plot(x_fine, interpolated_sine{i}, '--', 'Color', colors(i,:), 'LineWidth', 1.2);
end

% Dodawanie tytułu i etykiet osi do dolnego wykresu.
title('Interpolacja wielomianowa funkcji sinusoidalnej');
xlabel('x');
ylabel('f(x)');

% Tworzenie etykiet dla legendy dla funkcji sinusoidalnej.
% (Można by użyć tych samych legend_labels, jeśli nazwa funkcji dokładnej byłaby ogólna,
% ale tutaj tworzymy nowe dla przejrzystości, zmieniając tylko pierwszy element)
legend_labels_sine = cell(1, num_interpolations + 1);
legend_labels_sine{1} = "Funkcja sinusoidalna (dokładna)";
for i = 1:num_interpolations
    legend_labels_sine{i+1} = "Interpolacja, n=" + string(node_counts(i)) + " węzłów";
end
legend(legend_labels_sine, 'Location', 'best');

grid on;
hold off;

% Zapis gotowego wykresu do pliku PNG.
% gcf (get current figure) odnosi się do aktualnie aktywnej figury.
saveas(gcf, 'zadanie1.png');

end % Koniec funkcji plot_runge_sine_interpolations

% ===== Pomocnicza funkcja do tworzenia macierzy Vandermonde'a =====
function V_matrix = get_vandermonde_matrix(x_nodes_vec)
% Tworzy macierz Vandermonde'a dla danego wektora węzłów interpolacji.
%
% Argumenty:
%   x_nodes_vec - Wektor wierszowy lub kolumnowy zawierający węzły interpolacji [x0, x1, ..., x_{n-1}].
%
% Zwraca:
%   V_matrix - Macierz Vandermonde'a (n x n), gdzie n jest liczbą węzłów.
%              Każdy wiersz macierzy V_matrix odpowiada jednemu węzłowi x_i i ma postać:
%              [x_i^0, x_i^1, x_i^2, ..., x_i^{n-1}]
%
% Przykład: dla x_nodes_vec = [x0, x1, x2] (n=3), macierz V będzie:
%   [ 1  x0  x0^2 ]
%   [ 1  x1  x1^2 ]
%   [ 1  x2  x2^2 ]

    % Pobranie liczby węzłów interpolacji (n).
    % length działa zarówno dla wektorów wierszowych, jak i kolumnowych.
    n_nodes = length(x_nodes_vec);
    
    % Inicjalizacja macierzy Vandermonde'a V_matrix jako macierzy kwadratowej n x n wypełnionej zerami.
    V_matrix = zeros(n_nodes);
    
    % Wypełnianie macierzy Vandermonde'a.
    % Pętla iteruje po każdym węźle interpolacji (każdym wierszu macierzy).
    for i_row = 1:n_nodes
        % Dla i_row-tego węzła x_nodes_vec(i_row), tworzymy i_row-ty wiersz macierzy V_matrix.
        % Wektor (0:n_nodes-1) to [0, 1, 2, ..., n_nodes-1].
        % Operacja x_nodes_vec(i_row) .^ (0:n_nodes-1) oblicza potęgi element-wise:
        % [x_nodes_vec(i_row)^0, x_nodes_vec(i_row)^1, ..., x_nodes_vec(i_row)^{n_nodes-1}].
        % To jest dokładnie i_row-ty wiersz macierzy Vandermonde'a.
        V_matrix(i_row, :) = x_nodes_vec(i_row) .^ (0:n_nodes-1);
    end
    
end % Koniec funkcji get_vandermonde_matrix