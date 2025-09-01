function [dates, y, M, c, ya] = test_approximation()
% Wyznacza aproksymację wielomianową danych przedstawiających produkcję energii.
% Dla kraju C oraz źródła energii S:
% dates - wektor energy_2025.C.S.Dates (daty pomiaru produkcji energii)
% y - wektor energy_2025.C.S.EnergyProduction (poziomy miesięcznych produkcji energii)
% M - stopień wielomianu aproksymacyjnego
% c - współczynniki wielomianu aproksymacyjnego: c = [c_M; ...; c_1; c_0]
% ya - wartości wielomianu aproksymacyjnego wyznaczone dla punktów danych
%       (rozmiar wektora ya powinien być taki sam jak rozmiar wektora y)


    load energy_2025

    % Wybierz kraj i źródło energii - wymagane co najmniej 100 danych
    C = 'Poland';  
    S = 'Coal';    

    dates = energy_2025.(C).(S).Dates;
    y = energy_2025.(C).(S).EnergyProduction;

    N = numel(y);
    if N < 100
        error('Za mało danych (mniej niż 100).');
    end

    M = 12; % stopień wielomianu

    x = linspace(0,1,N)'; % normalizacja do [0,1]

    % Wyznacz współczynniki wielomianu: c0...cM (rosnąco)
    c_polyfitqr = polyfit_qr(x, y, M);

    % Zwracamy c zgodnie z wymaganiami: [cM; ...; c0]
    c = flipud(c_polyfitqr);

    % Wartości wielomianu dla punktów x - polyval oczekuje malejąco
    ya = polyval(c', x);

    % Wykres
    figure;
    plot(dates, y, 'b.', 'DisplayName', 'Dane oryginalne');
    hold on;
    plot(dates, ya, 'r-', 'LineWidth', 2, 'DisplayName', ['Aproksymacja wielomianem stopnia ', num2str(M)]);
    title(['Aproksymacja produkcji energii w ', C, ', źródło: ', S]);
    xlabel('Data');
    ylabel('Produkcja energii (TWh)');
    legend('Location', 'best');
    grid on;
end

function c = polyfit_qr(x, y, M)
    n = numel(x);
    A = zeros(n, M+1);

    % Macierz Vandermonde: kolumny od potęgi 0 do M
    for j = 0:M
        A(:, j+1) = x.^j;
    end

    [Q, R] = qr(A, 0);
    c = R \ (Q' * y);
    % c to kolumnowy wektor [c0; c1; ...; cM]
end


