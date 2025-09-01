function [xvec,xdif,xsolution,ysolution,iterations] = impedance_bisection()
% Wyznacza miejsce zerowe funkcji impedance_difference metodą bisekcji.
% xvec - wektor z kolejnymi przybliżeniami miejsca zerowego, gdzie xvec(1)= (a+b)/2
% xdif - wektor różnic kolejnych przybliżeń miejsca zerowego
%   xdif(i) = abs(xvec(i+1)-xvec(i));
% xsolution - obliczone miejsce zerowe
% ysolution - wartość funkcji impedance_difference wyznaczona dla f=xsolution
% iterations - liczba iteracji wykonana w celu wyznaczenia xsolution

a = 1; % lewa granica przedziału poszukiwań miejsca zerowego
b = 10; % prawa granica przedziału poszukiwań miejsca zerowego
ytolerance = 1e-12; % tolerancja wartości funkcji w przybliżonym miejscu zerowym.
% Warunek abs(f1(xsolution))<ytolerance określa jak blisko zera ma znaleźć
% się wartość funkcji w obliczonym miejscu zerowym funkcji f1(), aby obliczenia
% zostały zakończone.
max_iterations = 1000; % maksymalna liczba iteracji wykonana przez alg. bisekcji

fa = impedance_difference(a);
fb = impedance_difference(b);

xvec = [];
xdif = [];
xsolution = Inf;
ysolution = Inf;
iterations = max_iterations;

for ii = 1:max_iterations
    c = (a + b) / 2;
    fc = impedance_difference(c);
    xvec(ii,1) = c;

    if ii > 1
        xdif(ii-1,1) = abs(xvec(ii) - xvec(ii-1));
    end
%Sprawdza, czy funkcja jest już blisko zera
    if abs(fc) < ytolerance
        xsolution = c;
        ysolution = fc;
        iterations = ii;
        break
    end

    if fa * fc < 0
        b = c;
        fb = fc;
    else
        a = c;
        fa = fc;
    end
end

% Wykresy
figure;

subplot(2,1,1)
plot(1:length(xvec), xvec, '-o');
title('Przybliżenia miejsca zerowego (xvec)');
xlabel('Iteracja');
ylabel('Częstotliwość [Hz]');
grid on;

subplot(2,1,2)
semilogy(1:length(xdif), xdif, '-o');
title('Różnice między kolejnymi przybliżeniami (xdif)');
xlabel('Iteracja');
ylabel('|x_{n+1} - x_n|');
grid on;

end

% ------------------------
% Funkcja pomocnicza z zadania 1:
function impedance_delta = impedance_difference(f)
% impedance_difference - różnica między modułem impedancji a wartością odniesienia 75.

if f <= 0
    error('Częstotliwość musi być większa od zera.');
end

R = 525;
L = 3;
C = 7e-5;
M = 75;

real_part = 1 / R;
imag_part = 2 * pi * f * C - 1 / (2 * pi * f * L);
Z = 1 / sqrt(real_part^2 + imag_part^2);

impedance_delta = Z - M;
end