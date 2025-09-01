function [ft_5, yrmax, Nt, xr, yr, integration_error] = monte_carlo_accuracy_evaluation()
    % Numeryczne całkowanie metodą Monte Carlo.
    %
    % ft_5 - gęstość funkcji prawdopodobieństwa dla n=5
    %
    % yrmax - maksymalna dopuszczalna wartość współrzędnej y losowanych punktów
    %
    % Nt - wektor wierszowy zawierający liczby losowań, dla których obliczano
    %     wektor błędów całkowania integration_error.
    %
    % [xr, yr] - tablice komórkowe zawierające informacje o wylosowanych punktach.
    %     Tablice te mają rozmiar [1, length(Nt)]. W komórkach xr{1,i} oraz yr{1,i}
    %     zawarte są współrzędne x oraz y wszystkich punktów zastosowanych
    %     do obliczenia całki przy losowaniu Nt(1,i) punktów.
    %
    % integration_error - wektor wierszowy. Każdy element integration_error(1,i)
    %     zawiera błąd całkowania obliczony dla liczby losowań równej Nt(1,i).
    %     Zakładając, że obliczona wartość całki dla Nt(1,i) próbek wynosi
    %     integration_result, błąd jest definiowany jako:
    %     integration_error(1,i) = abs(integration_result - reference_value),
    %     gdzie reference_value to wartość referencyjna całki.

reference_value = 0.0473612919396179; % wartość referencyjna całki

% Obliczenie ft_5: gęstość funkcji prawdopodobieństwa dla t=5
% This now uses the Normal PDF N(t; mu=10, sigma=3)
ft_5 = failure_density_function(5);

xrmax = 5; % Koniec przedziału całkowania [0, xrmax]

% Wyznaczenie yrmax - maksymalnej wartości funkcji w przedziale [0, xrmax]
% Dla rozkładu Normalnego N(mu, sigma^2), z parametrami mu_pdf=10, sigma_pdf=3.
mu_pdf = 10; 
% sigma_pdf = 3; % Not directly needed for t_mode calculation logic itself

% Tryb (miejsce maksimum globalnego) dla rozkładu Normalnego to mu_pdf.
t_mode_true = mu_pdf; 

% Funkcja f(t) (Normal PDF) rośnie na (-inf, t_mode_true] i maleje na [t_mode_true, inf).
% Interwał całkowania to [0, xrmax] = [0, 5].
% Ponieważ xrmax (5) < t_mode_true (10), funkcja rośnie na całym przedziale [0, 5].
% Zatem maksimum na [0, xrmax] występuje w xrmax.
yrmax = failure_density_function(xrmax); 
% Zauważ, że yrmax będzie równe ft_5, ponieważ xrmax=5.

Nt = 5:50:10^4;
num_iterations = length(Nt);

% Pre-alokacja tablic komórkowych i wektora błędów
xr = cell(1, num_iterations);
yr = cell(1, num_iterations);
integration_error = zeros(1, num_iterations);

% Pętla do obliczania całki i błędu dla różnych liczb punktów Nt
for i = 1:num_iterations
    N_current = Nt(i);
    
    % Wywołanie funkcji monte_carlo_integral
    [integration_result, current_x_coords, current_y_coords] = ...
        monte_carlo_integral(N_current, xrmax, yrmax);
    
    % Zapisanie wylosowanych punktów
    xr{1,i} = current_x_coords;
    yr{1,i} = current_y_coords;
    
    % Obliczenie i zapisanie błędu całkowania
    integration_error(1,i) = abs(integration_result - reference_value);
end

% Generowanie wykresu zależności błędu całkowania od liczby losowanych punktów
hFig = figure('Visible', 'off'); % Utwórz nowe okno figury (niewidoczne dla Gradera)
loglog(Nt, integration_error, '-o', 'MarkerSize', 3, 'LineWidth', 1); 

xlabel('Liczba losowanych punktów (N_t)');
ylabel('Błąd całkowania');
title({'Zależność błędu całkowania od liczby losowanych punktów', '(Metoda Monte Carlo)'});
grid on;
axis tight; 

% Zapis wykresu do pliku
saveas(hFig, 'zadanie4.png');
% close(hFig); % Opcjonalnie zamknij figurę
end


% --- Funkcje lokalne ---

function [integral_approximation, x, y] = monte_carlo_integral(N, xmax, ymax)
% Oblicza przybliżoną wartość całki oznaczonej metodą Monte Carlo.

x = rand(1, N) * xmax;
y = rand(1, N) * ymax;

fx_values = failure_density_function(x); % x jest wektorem z [0, xmax]

points_under_curve = sum(y <= fx_values);

S = xmax * ymax; 

if N == 0
    integral_approximation = 0;
else
    integral_approximation = (points_under_curve / N) * S;
end
end

function ft = failure_density_function(t)
% Zwraca wartości funkcji gęstości prawdopodobieństwa Normalnego.
% f(t) = (1 / (sigma * sqrt(2*pi))) * exp(-(t - mu)^2 / (2 * sigma^2))
% Parametry: sigma = 3, mu = 10

sigma = 3;
mu = 10;

% Obliczenia dla rozkładu Normalnego
% Funkcja jest zdefiniowana dla wszystkich rzeczywistych t.
% Dla t będącego wektorem, operacje .* i .^ zapewniają obliczenia element-wise.
term1_denominator = sigma * sqrt(2*pi);
term1 = 1 / term1_denominator; % Skalar

exponent_numerator = -(t - mu).^2; % Może być wektorem jeśli t jest wektorem
exponent_denominator = 2 * sigma^2; % Skalar
term2 = exp(exponent_numerator / exponent_denominator); % Może być wektorem

ft = term1 .* term2; % Wynik jest tego samego rozmiaru co t

% Uwaga: Rozkład Normalny jest zdefiniowany dla wszystkich t.
% W kontekście czasu (t), ujemne wartości mogą nie mieć sensu fizycznego,
% ale standardowa PDF jest używana. Integral od 0 do xrmax jest na dodatniej osi.
% Nie ma potrzeby specjalnego traktowania t <= 0, chyba że problem by to wymuszał,
% np. definiując f(t)=0 dla t<0. Punkty x są losowane z [0, xrmax], więc
% funkcja będzie wywoływana tylko dla nieujemnych t w monte_carlo_integral.
end
