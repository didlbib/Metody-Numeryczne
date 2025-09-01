function velocity_delta = velocity_difference(t)
% t - czas od startu rakiety
 % Parametry
     % Stałe i parametry
     g = 1.622;        % przyspieszenie grawitacyjne Księżyca [m/s^2]
    m0 = 150000;      % masa początkowa rakiety [kg]
    q = 2700;         % tempo zużycia paliwa [kg/s]
    u = 2000;         % prędkość wylotowa gazów [m/s]
    M = 700;          % wartość odniesienia prędkości [m/s]

    % Sprawdzenie warunków fizycznych
    if t <= 0
        error('Czas t musi być większy od zera.');
    end

    if m0 - q*t <= 0
        error('Czas t jest zbyt duży – masa rakiety nie może być ujemna lub zerowa.');
    end

    % Wzór na prędkość rakiety (z poprawką grawitacyjną)
    v = u * log(m0 / (m0 - q*t)) - g*t;

    % Obliczenie różnicy względem wartości odniesienia
    velocity_delta = v - M;
end