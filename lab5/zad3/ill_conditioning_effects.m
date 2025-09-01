function [matrix_sizes, condition_numbers, interpolation_error_exact, interpolation_error_perturbed] = ...
        ill_conditioning_effects()
% Określa wpływ współczynnika uwarunkowania macierzy Vandermonde'a na dokładność interpolacji.
% Generuje trzy wykresy ilustrujące uwarunkowanie macierzy i błędy interpolacji.
%
% matrix_sizes - rozmiar testowych macierzy Vandermonde'a
% condition_numbers - współczynniki uwarunkowania testowych macierzy Vandermonde'a
% interpolation_error_exact - maksymalna różnica między referencyjnymi
%       a obliczonymi współczynnikami wielomianu, gdy b zawiera
%       wartości funkcji kwadratowej 
% interpolation_error_perturbed - maksymalna różnica między referencyjnymi
%       a obliczonymi współczynnikami wielomianu, gdy b zawiera
%       zaburzone wartości funkcji kwadratowej 

   
    % Zakres rozmiarów macierzy (od 5 do 100)
    matrix_sizes = 5:100;
    num_points = length(matrix_sizes);

% Inicjalizacja wektorów wynikowych
    condition_numbers = zeros(1, num_points);
    interpolation_error_exact = zeros(1, num_points);
    interpolation_error_perturbed = zeros(1, num_points);

    %===========================================================================
    % Część 1: Obliczanie współczynnika uwarunkowania macierzy Vandermonde'a
    %===========================================================================
    for index = 1:num_points
        size_n = matrix_sizes(index);
        interpolation_nodes = linspace(-1, 1, size_n)';% równomiernie rozmieszczone węzły
        V = get_vandermonde_matrix(interpolation_nodes);% macierz Vandermonde'a
        condition_numbers(index) = cond(V);  % współczynnik uwarunkowania
    end
     % Znalezienie indeksu, dla którego uwarunkowanie przekracza 10^8
    threshold_index = find(condition_numbers >= 1e8, 1);

     % Utworzenie układu 3 wykresów jeden pod drugim
    tiledlayout(3, 1, 'Padding', 'compact', 'TileSpacing', 'compact');

    % Wykres 1: Współczynnik uwarunkowania macierzy Vandermonde'a
      
    nexttile;
    semilogy(matrix_sizes, condition_numbers, 'LineWidth', 1.2);
    grid on;
    title('Współczynnik uwarunkowania macierzy Vandermonde''a');
    xlabel('Rozmiar macierzy');
    ylabel('cond(V)');

     % Dodanie pionowej linii, gdzie cond(V) przekracza 10^8
    if ~isempty(threshold_index)
        size_threshold = matrix_sizes(threshold_index);
        xline(size_threshold, '--', 'cond(V) > 10^8', ...
            'LabelOrientation', 'horizontal', ...
            'LabelVerticalAlignment', 'top', ...
            'LabelHorizontalAlignment', 'left', ...
            'Color', [0.494 0.184 0.556]);
    end


    %===========================================================================
    % Część 2: Dokładność interpolacji funkcji kwadratowej  (bez zakłóceń)
    %===========================================================================
    for index = 1:num_points
        size_n = matrix_sizes(index);
        interpolation_nodes = linspace(-1, 1, size_n)';
        V = get_vandermonde_matrix(interpolation_nodes);
        b_exact = interpolation_nodes.^2;  % f(x) = x^2

        computed_coefficients = V \ b_exact;  % współczynniki wielomianu interpolacyjnego
        reference_coefficients = [zeros(2,1); 1; zeros(size_n - 3,1)];% oczekiwany wielomian: tylko x^2

        interpolation_error_exact(index) = max(abs(computed_coefficients - reference_coefficients));% błąd maksymalny
    end

    % Wykres 2  Błąd interpolacji bez zakłóceń
    nexttile;
    plot(matrix_sizes, interpolation_error_exact, 'LineWidth', 1.2);
    grid on;
    title('Błąd interpolacji bez zaburzeń danych');
    xlabel('Rozmiar macierzy');
    ylabel('Max|błąd współczynników|');

    %===========================================================================
    % Część 3: Dokładność interpolacji dla danych zaburzonych
    %===========================================================================
    for index = 1:num_points
        size_n = matrix_sizes(index);
        interpolation_nodes = linspace(-1, 1, size_n)';
        V = get_vandermonde_matrix(interpolation_nodes);

         % Dodanie szumu do wartości funkcji kwadratowej (symulacja błędu pomiaru)
        b_perturbed = interpolation_nodes.^2 + rand(size_n, 1) * 1e-9;

        computed_coefficients = V \ b_perturbed; % interpolacja danych zaburzonych
        reference_coefficients = [zeros(2,1); 1; zeros(size_n - 3,1)];

        interpolation_error_perturbed(index) = max(abs(computed_coefficients - reference_coefficients));
    end

    % Wykres 3 Błąd interpolacji przy danych zaburzonych
    nexttile;
    semilogy(matrix_sizes, interpolation_error_perturbed, 'LineWidth', 1.2);
    grid on;
    title('Błąd interpolacji przy danych zaburzonych');
    xlabel('Rozmiar macierzy');
    ylabel('Max|błąd współczynników|');
end

function V = get_vandermonde_matrix(x)
% Buduje macierz Vandermonde’a na podstawie wektora węzłów interpolacji x.
% Każda kolumna zawiera x do kolejnych potęg: x^0, x^1, ..., x^(N-1)
    N = length(x);
    V = zeros(N);
    for i = 1:N
        V(:, i) = x.^(i - 1);  % i-ta kolumna: x^(i-1)
    end
end
