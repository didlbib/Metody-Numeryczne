function [dates, y, rmse_values, M, c, ya] = calculate_rmse()
% 1) Wyznacza pierwiastek błędu średniokwadratowego w zależności od stopnia
%    aproksymacji wielomianowej danych przedstawiających produkcję energii.
% 2) Wyznacza i przedstawia na wykresie aproksymację wielomianową wysokiego
%    stopnia danych przedstawiających produkcję energii.
% Dla kraju C oraz źródła energii S:
% dates - wektor energy_2025.C.S.Dates (daty pomiaru produkcji energii)
% y - wektor energy_2025.C.S.EnergyProduction (poziomy miesięcznych produkcji energii)
% rmse_values(i,1) - RMSE wyznaczony dla wektora y i wielomianu i-tego stopnia
%     Rozmiar kolumnowego wektora wynosi length(y)-1.
% M - stopień wielomianu aproksymacyjnego przedstawionego na wykresie
% c - współczynniki wielomianu aproksymacyjnego przedstawionego na wykresie:
%       c = [c_M; ...; c_1; c_0]
% ya - wartości wielomianu aproksymacyjnego wyznaczone dla punktów danych
%       (rozmiar wektora ya powinien być taki sam jak rozmiar wektora y)



    M = 90; % stopień wielomianu do wykresu (możesz zmienić, jeśli chcesz)

    load energy_2025

    % --- Wybór danych ---
    C = 'Germany'; % zmień na wybrany kraj
    S = 'Wind';    % zmień na wybrane źródło energii
    
    dates = energy_2025.(C).(S).Dates;
    y = energy_2025.(C).(S).EnergyProduction;

    N = numel(y);
    degrees = 1:(N-1);
    x = linspace(0,1,N)'; % znormalizowana domena

    rmse_values = zeros(numel(degrees),1);

    % Oblicz RMSE dla każdego stopnia wielomianu
    for m = degrees
        c_m = polyfit_qr(x, y, m);
        c_m = c_m(end:-1:1); % odwrócenie do polyval
        y_approx = polyval(c_m, x);

        rmse_values(m) = sqrt(mean((y - y_approx).^2));
    end

    % Aproksymacja wielomianu wysokiego stopnia (do wykresu)
    c = polyfit_qr(x, y, M);
    c = c(end:-1:1);
    ya = polyval(c, x);

    % --- Wykresy ---
    figure;

    % Wykres RMSE vs stopień wielomianu
    subplot(2,1,1);
    plot(degrees, rmse_values, 'b-', 'LineWidth', 1.5);
    grid on;
    xlabel('Stopień wielomianu');
    ylabel('RMSE');
    title('RMSE aproksymacji wielomianowej w zależności od stopnia');

    % Wykres danych i aproksymacji wysokiego stopnia
    subplot(2,1,2);
    plot(dates, y, 'ko', 'MarkerSize', 3, 'DisplayName', 'Dane oryginalne');
    hold on;
    plot(dates, ya, 'r-', 'LineWidth', 1.5, 'DisplayName', ['Wielomian stopnia ', num2str(M)]);
    grid on;
    xlabel('Data');
    ylabel('Produkcja energii (TWh)');
    title(['Aproksymacja wielomianowa stopnia ', num2str(M)]);
    legend('Location','best');
end

function c = polyfit_qr(x, y, M)
    % Wyznacza współczynniki wielomianu stopnia M metodą rozkładu QR.
    % c - kolumnowy wektor wsp. wielomianu c = [c_0; ...; c_M]

    n = numel(x);
    A = zeros(n, M+1);
    for j = 0:M
        A(:, j+1) = x.^j;
    end

    [Q, R] = qr(A, 0);  % zredukowany rozkład QR
    c = R \ (Q' * y);
end

