function [N, x_uniform, y_fine_uniform, x_chebyshev, y_fine_chebyshev] = ...
        compare_uniform_vs_chebyshev()
% Funkcja ilustruje porównanie działania interpolacji wielomianowej funkcji
% Rungego wyznaczonej dla a) węzłów rozmieszczonych równomiernie,
% b) węzłów Czebyszewa.
% N - liczba węzłów interpolacji wynosi z przedziału [12,20].
% Funkcja zwraca następujące wektory wierszowe:
% x_uniform - węzły interpolacji rozmieszczone równomiernie
% y_fine_uniform - interpolacja wielomianowa wyznaczona dla
%   równomiernie rozmieszczonych węzłów interpolacji (na gęstej siatce x_fine)
% x_chebyshev - węzły Czebyszewa
% y_fine_chebyshev - interpolacja wielomianowa wyznaczona dla węzłów Czebyszewa (na gęstej siatce x_fine)
%
% Oznaczonie TODO wskazuje fragmenty kodu wymagające zmian.
% W tym przypadku kod startowy jest już w większości kompletny,
% a zadaniem jest zrozumienie, uzupełnienie drobnych braków (jeśli są)
% i dodanie szczegółowych komentarzy.

    % TODO: Określ liczbę węzłów interpolacji N nie mniejszą niż 12 i nie większą niż 20.
    % Liczba węzłów interpolacji. Wybrano N=16, co mieści się w zadanym przedziale [12, 20].
    % Zwiększanie N dla węzłów równomiernych pogarsza efekt Rungego.
    N = 16;

    % Wektor x_fine definiuje gęstą siatkę 1000 punktów w przedziale [-1, 1].
    % Służy do rysowania gładkich wykresów funkcji oryginalnej i interpolowanych wielomianów.
    % Nie należy go modyfikować, aby testy w Matlab Grader przebiegły pomyślnie.
    x_fine = linspace(-1, 1, 1000);

    % y_fine_reference to wartości funkcji Rungego 1/(1+25x^2) na gęstej siatce x_fine.
    % Służy jako referencja (dokładny wykres funkcji) do porównania z interpolacjami.
    y_fine_reference = 1 ./ (1 + 25 * x_fine.^2);

    % --- Węzły równomierne ---
    % Generowanie N węzłów interpolacji rozmieszczonych równomiernie w przedziale [-1, 1].
    % Funkcja linspace(-1, 1, N) tworzy N punktów, włączając -1 i 1.
    x_uniform = linspace(-1, 1, N);

    % Obliczanie wartości funkcji Rungego w węzłach równomiernych.
    % Te wartości (y_uniform) będą użyte do wyznaczenia wielomianu interpolacyjnego.
    y_uniform = 1 ./ (1 + 25 * x_uniform.^2);

    % TODO: Zastosuj funkcję get_vandermonde_matrix do zbudowania macierzy Vandermonde'a
    % Tworzenie macierzy Vandermonde'a dla węzłów równomiernych x_uniform.
    % Macierz V ma wymiary N x N. Każdy wiersz odpowiada jednemu węzłowi x_i,
    % a kolumny zawierają kolejne potęgi węzła: [x_i^(N-1), x_i^(N-2), ..., x_i^1, x_i^0].
    V_uniform = get_vandermonde_matrix(x_uniform, N);

    % TODO: Wyznacz coeff_uniform: współczynniki wielomianu interpolacji
    % Obliczanie współczynników wielomianu interpolacyjnego p(x) = c_1*x^(N-1) + ... + c_N*x^0.
    % Rozwiązujemy układ równań liniowych V_uniform * coeff_uniform = y_uniform'.
    % y_uniform jest wektorem wierszowym, więc transponujemy go na kolumnowy (y_uniform').
    coeff_uniform = V_uniform \ y_uniform'; % coeff_uniform będzie wektorem kolumnowym

    % Tworzenie macierzy "Vandermonde'a" dla gęstej siatki x_fine.
    % Ta macierz, V_fine, ma wymiary length(x_fine) x N.
    % Służy do obliczenia wartości wielomianu interpolacyjnego (o współczynnikach coeff_uniform)
    % w punktach siatki x_fine.
    % Każdy wiersz odpowiada jednemu punktowi z x_fine, a kolumny potęgom jak poprzednio.
    V_fine = get_vandermonde_matrix(x_fine, N);

    % Obliczanie wartości interpolowanego wielomianu na gęstej siatce x_fine.
    % y_fine_uniform = V_fine * coeff_uniform.
    % Wynik jest transponowany, aby y_fine_uniform był wektorem wierszowym,
    % zgodnie z wymaganiami funkcji zwracającej wartości.
    y_fine_uniform = (V_fine * coeff_uniform)';

    % --- Węzły Czebyszewa ---
    % TODO: Dodaj kod wyznaczający wielomian interpolujący funkcję Rungego
    % zdefiniowany dla węzłów Czebyszewa drugiego rodzaju.

    % Generowanie N węzłów Czebyszewa drugiego rodzaju w przedziale [-1, 1].
    % funkcja pomocnicza get_chebyshev_nodes.
    % Węzły te są zagęszczone na krańcach przedziału, co pomaga zredukować efekt Rungego.
    x_chebyshev = get_chebyshev_nodes(N);

    % Obliczanie wartości funkcji Rungego w węzłach Czebyszewa.
    % Te wartości (y_chebyshev) będą użyte do wyznaczenia wielomianu interpolacyjnego.
    y_chebyshev = 1 ./ (1 + 25 * x_chebyshev.^2);

    % TODO: Zastosuj funkcję get_vandermonde_matrix do zbudowania macierzy Vandermonde'a
    % Tworzenie macierzy Vandermonde'a dla węzłów Czebyszewa x_chebyshev.
    % Struktura macierzy jest analogiczna do V_uniform.
    V_chebyshev = get_vandermonde_matrix(x_chebyshev, N);

    % Obliczanie współczynników wielomianu interpolacyjnego dla węzłów Czebyszewa.
    % Rozwiązujemy układ V_chebyshev * coeff_chebyshev = y_chebyshev'.
    coeff_chebyshev = V_chebyshev \ y_chebyshev'; % coeff_chebyshev będzie wektorem kolumnowym

    % Obliczanie wartości wielomianu interpolacyjnego (wyznaczonego na węzłach Czebyszewa)
    % na gęstej siatce x_fine.
    % Używamy tej samej macierzy V_fine, co poprzednio, ponieważ x_fine i stopień wielomianu (N-1) są takie same.
    % y_fine_chebyshev = V_fine * coeff_chebyshev.
    % Wynik jest transponowany, aby y_fine_chebyshev był wektorem wierszowym.
    y_fine_chebyshev = (V_fine * coeff_chebyshev)';

 
    % TODO: Zdefiniuj elementy wykresu opisane w punkcie 4 oraz tytuły wykresów i opis osi.
    figure; % Utworzenie nowego okna figury

    % Górny wykres: interpolacja dla węzłów równomiernych
    subplot(2,1,1); % Wybór pierwszego (górnego) sub-wykresu w układzie 2x1
    plot(x_fine, y_fine_reference, 'k-', 'LineWidth', 2); % Wykres funkcji Rungego (referencja) - czarna linia ciągła
    hold on; % Pozwala na dodawanie kolejnych krzywych do tego samego wykresu
    plot(x_uniform, y_uniform, 'ro', 'MarkerSize', 6, 'MarkerFaceColor', 'r'); % Węzły interpolacji - czerwone kółka
    plot(x_fine, y_fine_uniform, 'b--', 'LineWidth', 1.5); % Wykres interpolacji - niebieska linia przerywana
    hold off; % Zakończenie dodawania krzywych
    title('Interpolacja dla równomiernych węzłów interpolacji'); % Tytuł wykresu
    xlabel('x'); % Etykieta osi X
    ylabel('y'); % Etykieta osi Y
    legend('Funkcja Rungego', 'Węzły interpolacji', 'Interpolacja', 'Location', 'Best'); % Legenda

    % Dolny wykres: interpolacja dla węzłów Czebyszewa
    subplot(2,1,2); % Wybór drugiego (dolnego) sub-wykresu
    plot(x_fine, y_fine_reference, 'k-', 'LineWidth', 2); % Wykres funkcji Rungego (referencja)
    hold on;
    plot(x_chebyshev, y_chebyshev, 'ro', 'MarkerSize', 6, 'MarkerFaceColor', 'r'); % Węzły Czebyszewa - czerwone kółka
    plot(x_fine, y_fine_chebyshev, 'b--', 'LineWidth', 1.5); % Wykres interpolacji dla węzłów Czebyszewa
    hold off;
    title('Interpolacja dla węzłów Czebyszewa drugiego rodzaju'); % Tytuł wykresu
    xlabel('x'); % Etykieta osi X
    ylabel('y'); % Etykieta osi Y
    legend('Funkcja Rungego', 'Węzły interpolacji', 'Interpolacja', 'Location', 'Best'); % Legenda

    % Zapis wykresu do pliku
    saveas(gcf, 'zadanie2.png');
end

% --- Funkcja: Węzły Czebyszewa drugiego rodzaju ---
% TODO: Napisz kod funkcji get_chebyshev_nodes na podstawie powyżej przedstawionych wzorów
% na węzły Czebyszewa drugiego rodzaju.
function nodes = get_chebyshev_nodes(N)
% Generuje N węzłów Czebyszewa drugiego rodzaju w przedziale [-1, 1].
% Wzór: x_k = cos(k*pi / (N-1)) dla k = 0, 1, ..., N-1.
% N - liczba węzłów.

    % Tworzenie wektora indeksów k od 0 do N-1.
    k = 0:(N - 1);
    % Obliczanie węzłów Czebyszewa zgodnie ze wzorem.
    % Wynikiem jest wektor wierszowy.
    nodes = cos(pi * k / (N - 1));
end

% --- Funkcja: Macierz Vandermonde'a ---
% TODO: Zdefiniuj kod funkcji get_vandermonde_matrix korzystając z zadania 1.
function V = get_vandermonde_matrix(x, N)
% Generuje macierz Vandermonde'a.
% Macierz V ma M wierszy (gdzie M = length(x)) i N kolumn.
% Każdy wiersz i macierzy V odpowiada x(i) i ma postać:
% [x(i)^(N-1), x(i)^(N-2), ..., x(i)^1, x(i)^0]

    % Pobranie liczby punktów w wektorze x, co określi liczbę wierszy macierzy V.
    M = length(x);
    % Inicjalizacja macierzy V zerami o wymiarach M x N.
    V = zeros(M, N);

    % Pętla po kolumnach macierzy V (od 1 do N).
    % W i-tej kolumnie umieszczamy wartości x podniesione do potęgi (N-i).
    % Np. dla i=1, potęga to N-1 (pierwsza kolumna, najwyższa potęga).
    % Dla i=N, potęga to N-N = 0 (ostatnia kolumna, x^0).
    for i = 1:N
        % Jeśli x jest wektorem wierszowym, x.^(N-i) też jest wierszowy.
        % Przypisanie do V(:,i) automatycznie transponuje go na kolumnę, jeśli trzeba.
        V(:, i) = x(:).^(N - i); % Użycie x(:) zapewnia, że x jest traktowany jako wektor kolumnowy
                                
    end
end