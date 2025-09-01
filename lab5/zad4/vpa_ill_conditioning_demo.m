function [matrix_sizes, condition_numbers, interpolation_error_exact, interpolation_error_perturbed] = ...
        vpa_ill_conditioning_demo()
% Określa wpływ współczynnika uwarunkowania macierzy Vandermonde'a na dokładność interpolacji.
% Generuje trzy wykresy ilustrujące uwarunkowanie macierzy i błędy interpolacji.
% W obliczeniach stosuje arytmetykę zmiennoprzecinkową o wyższej precyzji.
%
% matrix_sizes - rozmiar testowych macierzy Vandermonde'a
% condition_numbers - współczynniki uwarunkowania testowych macierzy Vandermonde'a
% interpolation_error_exact - maksymalna różnica między referencyjnymi
%       a obliczonymi współczynnikami wielomianu, gdy b zawiera
%       wartości funkcji kwadratowej 
% interpolation_error_perturbed - maksymalna różnica między referencyjnymi
%       a obliczonymi współczynnikami wielomianu, gdy b zawiera
%       zaburzone wartości funkcji kwadratowej 

    a = vpa(-1);
    b = vpa(1);

    digits(50);  % Precyzja 50 cyfr

    matrix_sizes = 4:48:100;
    num_points = length(matrix_sizes);

    condition_numbers = zeros(1, num_points);
    interpolation_error_exact = zeros(1, num_points);
    interpolation_error_perturbed = zeros(1, num_points);

    %===========================================================================
    % Część 1: Współczynnik uwarunkowania
    %===========================================================================
    for index = 1:num_points
        size_n = matrix_sizes(index);
        indices = vpa(0:size_n-1)';
        interpolation_nodes = a + indices * (b - a) / vpa(size_n - 1);
        V = get_vandermonde_matrix(interpolation_nodes);
        condition_numbers(index) = double(cond(V));
    end

    threshold_index = find(condition_numbers >= 1e8, 1);

    tiledlayout(3, 1, 'Padding', 'compact', 'TileSpacing', 'compact');
    nexttile;
    semilogy(matrix_sizes, condition_numbers, 'LineWidth', 1.2);
    title('Współczynnik uwarunkowania macierzy Vandermonde''a');
    xlabel('Rozmiar macierzy');
    ylabel('cond(V)');
    grid on;

    if ~isempty(threshold_index)
        size_threshold = matrix_sizes(threshold_index);
        xline(size_threshold, ':', 'cond(V) > 10^8', 'LabelOrientation',...
            'horizontal', 'LabelVerticalAlignment', 'top',...
            'LabelHorizontalAlignment', 'left', 'LineWidth', 2, ...
            'Color', [0.494 0.184 0.556]);
    end

    %===========================================================================
    % Część 2: Interpolacja bez zaburzeń
    %===========================================================================
    for index = 1:num_points
        size_n = matrix_sizes(index);
        indices = vpa(0:size_n-1)';
        interpolation_nodes = a + indices * (b - a) / vpa(size_n - 1);
        V = get_vandermonde_matrix(interpolation_nodes);

        a2 = vpa(1);
        b_exact = a2 * interpolation_nodes.^2;
        reference_coefficients = [vpa(0); vpa(0); a2; vpa(zeros(size_n - 3, 1))];
        computed_coefficients = V \ b_exact;

        interpolation_error_exact(index) = double(max(abs(computed_coefficients - reference_coefficients)));
    end

    nexttile;
    plot(matrix_sizes, interpolation_error_exact, 'LineWidth', 1.2);
    title('Błąd interpolacji bez zaburzeń danych');
    xlabel('Rozmiar macierzy');
    ylabel('Max|błąd współczynników|');
    grid on;

    %===========================================================================
    % Część 3: Interpolacja z szumem
    %===========================================================================
    for index = 1:num_points
        size_n = matrix_sizes(index);
        indices = vpa(0:size_n-1)';
        interpolation_nodes = a + indices * (b - a) / vpa(size_n - 1);
        V = get_vandermonde_matrix(interpolation_nodes);

        a2 = vpa(1);
        noise = vpa(rand(size_n, 1)) * vpa(1e-9);
        b_perturbed = a2 * interpolation_nodes.^2 + noise;
        reference_coefficients = [vpa(0); vpa(0); a2; vpa(zeros(size_n - 3, 1))];
        computed_coefficients = V \ b_perturbed;

        interpolation_error_perturbed(index) = double(max(abs(computed_coefficients - reference_coefficients)));
    end

    nexttile;
    semilogy(matrix_sizes, interpolation_error_perturbed, 'LineWidth', 1.2);
    title('Błąd interpolacji przy zaburzonych danych');
    xlabel('Rozmiar macierzy');
    ylabel('Max|błąd współczynników|');
    grid on;

   exportgraphics(gcf, 'zadanie4.png', 'Resolution', 300);

end

function V = get_vandermonde_matrix(x)
    N = length(x);
    V = vpa(zeros(N)); 
    for j = 1:N
        V(:, j) = x.^(j - 1);
    end
end
