function [coef_double, coef_vpa, y_double, y_vpa, y_mix] = ...
        interpolation_precision_comparison()
% Funkcja ilustrująca wpływ precyzji obliczeń na interpolację wielomianową.
% coef_double - wsp. wielomianu interpolacyjnego wyznaczone operując na zmiennych double
% coef_vpa - wsp. wielomianu interpolacyjnego wyznaczone operując na zmiennych vpa
% Wartości wielomianów interpolacyjnych wyznaczone dla x_fine = linspace(-1, 1, 1000):
% y_double - wartości double wielomianu określonego przez coef_double
% y_vpa - wartości vpa wielomianu określonego przez coef_vpa
% y_mix - wartości double wielomianu określonego przez double(coef_vpa)

    % Ustaw precyzję dla zmiennych vpa
    digits(50);
    
    % Liczba węzłów
    n = 80;
    
    % Węzły równomierne (double)
    x_double = linspace(-1, 1, n)';
    f_double = 1 ./ (1 + 25 * x_double.^2);  % funkcja Rungego
    
    % --- Macierz Vandermonde (double) ---
    V_double = get_vandermonde_matrix(x_double);
    
    % Współczynniki w double
    coef_double = V_double \ f_double;
    
    % --- Węzły i wartości w vpa ---
    x_vpa = vpa(x_double);
    f_vpa = vpa(f_double);
    
    % Macierz Vandermonde (vpa)
    V_vpa = get_vandermonde_matrix_vpa(x_vpa);
    
    % Współczynniki w vpa
    coef_vpa = V_vpa \ f_vpa;
    
    % --- Wyliczanie wartości wielomianu ---
    x_fine = linspace(-1, 1, 1000)';
    y_double = polyval(coef_double, x_fine);              % double
    y_vpa = polyval_vpa(coef_vpa, vpa(x_fine));           % vpa
    y_mix = polyval(double(coef_vpa), x_fine);            % mieszane (vpa->double)
    
    % --- Rysowanie wykresu ---
    figure;
    plot(x_fine, y_double, 'b-', 'DisplayName', 'Interpolacja double');
    hold on;
    plot(x_fine, double(y_vpa), 'r--', 'DisplayName', 'Interpolacja vpa');
    plot(x_fine, y_mix, 'g-.', 'DisplayName', 'Interpolacja double(coef\_vpa)');
    plot(x_double, f_double, 'ko', 'DisplayName', 'Węzły');
    legend('Location', 'best');
    xlabel('x');
    ylabel('Wartość interpolowana');
    title('Wpływ precyzji obliczeń na interpolację wielomianową');
    grid on;
    hold off;
    
    % Zapis do pliku
    saveas(gcf, 'zadanie5.png');
end

function V = get_vandermonde_matrix(x)
    n = length(x);
    V = zeros(n);
    for j = 1:n
        V(:, j) = x.^(n - j);
    end
end

function V = get_vandermonde_matrix_vpa(x)
    n = length(x);
    V = sym(zeros(n));
    for j = 1:n
        V(:, j) = x.^(n - j);
    end
    V = vpa(V);
end

function y = polyval_vpa(coef, x)
    % Horner dla vpa
    n = length(coef);
    y = coef(1);
    for k = 2:n
        y = y .* x + coef(k);
    end
end







