function [xvec,xdif,xsolution,ysolution,iterations] = velocity_bisection()

    % Wyznacza miejsce zerowe funkcji velocity_difference metodą bisekcji.
    % xvec - wektor z kolejnymi przybliżeniami miejsca zerowego, gdzie xvec(1)= (a+b)/2
    % xdif - wektor różnic kolejnych przybliżeń miejsca zerowego
    % xsolution - obliczone miejsce zerowe
    % ysolution - wartość funkcji velocity_difference dla t=xsolution
    % iterations - liczba wykonanych iteracji

    % Parametry metody
    a = 1;  % lewa granica przedziału
    b = 40; % prawa granica przedziału
    ytolerance = 1e-12;  % tolerancja
    max_iterations = 49;  % liczba iteracji

    xvec = zeros(max_iterations, 1);
    xdif = zeros(max_iterations - 1, 1);
    fa = velocity_difference(a);
    fb = velocity_difference(b);

    for ii = 1:max_iterations
        c = (a + b) / 2;
        fc = velocity_difference(c);
        xvec(ii) = c;

        if ii > 1
            xdif(ii - 1) = abs(xvec(ii) - xvec(ii - 1));
        end

        % Kontynuuj zawsze do 49 iteracji, ale zapamiętaj najlepsze rozwiązanie
        if abs(fc) < ytolerance && ~exist('xsolution', 'var')
            xsolution = c;
            ysolution = fc;
        end

        if fa * fc < 0
            b = c;
            fb = fc;
        else
            a = c;
            fa = fc;
        end
    end

    % Jeśli nie znaleziono lepszego rozwiązania, przypisz ostatnie c
    if ~exist('xsolution', 'var')
        xsolution = c;
        ysolution = fc;
    end

    iterations = max_iterations;

    % Wykresy
    figure;
    subplot(2, 1, 1);
    plot(1:max_iterations, xvec, 'bo-');
    xlabel('Numer iteracji');
    ylabel('Przybliżenie miejsca zerowego');
    title('Przybliżenia miejsca zerowego (metoda bisekcji)');

    subplot(2, 1, 2);
    semilogy(1:max_iterations - 1, xdif, 'r.-');
    xlabel('Numer iteracji');
    ylabel('|x_{n+1} - x_n|');
    title('Różnice kolejnych przybliżeń (skala log)');
end

function velocity_delta = velocity_difference(t)
    g = 1.622;       % przysp. grawitacyjne na Księżycu
    m0 = 150000;     % masa początkowa
    q = 2700;        % tempo zużycia paliwa
    u = 2000;        % prędkość wylotowa gazów
    M = 700;         % oczekiwana prędkość

    if t <= 0 || (m0 - q * t) <= 0
        error('Niepoprawny czas: %f', t);
    end

    v = u * log(m0 / (m0 - q * t)) - g * t;
    velocity_delta = v - M;
end