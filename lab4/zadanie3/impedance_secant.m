function [xvec,xdif,xsolution,ysolution,iterations] = impedance_secant()
% Wyznacza miejsce zerowe funkcji impedance_difference metodą siecznych.
% xvec - wektor z kolejnymi przybliżeniami miejsca zerowego;
%   xvec(1)=x2 przy założeniu, że x0 i x1 są punktami startowymi
% xdif - wektor różnic kolejnych przybliżeń miejsca zerowego
%   xdif(i) = abs(xvec(i+1)-xvec(i));
% xsolution - obliczone miejsce zerowe
% ysolution - wartość funkcji impedance_difference wyznaczona dla f=xsolution
% iterations - liczba iteracji wykonana w celu wyznaczenia xsolution

x0 = 1; % pierwszy punkt startowy metody siecznych
x1 = 10; % drugi punkt startowy metody siecznych
ytolerance = 1e-12;% tolerancja wartości funkcji w przybliżonym miejscu zerowym.
% Warunek abs(f1(xsolution))<ytolerance określa jak blisko zera ma znaleźć
% się wartość funkcji w obliczonym miejscu zerowym funkcji f1(), aby obliczenia
% zostały zakończone.
max_iterations = 1000; % maksymalna liczba iteracji wykonana przez alg. bisekcji

f0 = impedance_difference(x0);
f1 = impedance_difference(x1);

xvec = [];
xdif = [];

xsolution = Inf;
ysolution = Inf;
iterations = max_iterations;

for k = 1:max_iterations
    if f1 == f0
        error('Dzielenie przez zero – metoda siecznych nie może być kontynuowana.');
    end

    x2 = x1 - f1 * (x1 - x0) / (f1 - f0);
    f2 = impedance_difference(x2);
    xvec(k, 1) = x2;

    if k > 1
        xdif(k-1, 1) = abs(xvec(k) - xvec(k-1));
    end

    if abs(f2) < ytolerance
        xsolution = x2;
        ysolution = f2;
        iterations = k;
        break
    end

    x0 = x1;
    f0 = f1;
    x1 = x2;
    f1 = f2;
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