function impedance_delta = impedance_difference(f)
% impedance_difference - Wyznacza różnicę między modułem impedancji
% równoległego obwodu RLC a wartością odniesienia M = 75.

% Jeśli f <= 0, funkcja zgłasza błąd.

 % Sprawdzenie poprawności częstotliwości
    if f <= 0
        error('Częstotliwość musi być większa od zera.');
    end

    % Parametry obwodu
    R = 525;          % Rezystancja w omach
    L = 3;            % Indukcyjność w henrach
    C = 7e-5;         % Pojemność w faradach
    M = 75;           % Wartość odniesienia

    % Obliczenie pulsacji
    %omega = 2 * pi * f;

    %wzór na moduł impedancji równoległego obwodu
    real_part = 1 / R;
    imag_part = (2 * pi * f) * C - 1 / ((2 * pi * f) * L);
    Z_mod = 1 / sqrt(real_part^2 + imag_part^2);

    % Obliczenie różnicy pomiędzy modułem impedancji równoległego obwodu
    % RLC a wartością odniesienia M
    impedance_delta = Z_mod - M;
end