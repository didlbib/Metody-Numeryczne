function [circles, a, b, r_max] = generate_circles(n_max)
    % Wylosowanie wymiarów prostokąta i maksymalnego promienia
    a = 150 + (250 - 150) * rand;
    b = 50 + (100 - 50) * rand;
    r_max = 20 + (50 - 20) * rand;
    
    circles = zeros(n_max, 3);
    i = 1;
    
    while i <= n_max
        % Losowanie promienia i środka okręgu
        R = r_max * rand;
        if R <= 0
            continue;
        end
        X = R + (a - 2 * R) * rand;
        Y = R + (b - 2 * R) * rand;
        
        % Sprawdzenie kolizji
        collision = false;
        for j = 1:(i - 1)
            dist_centers = sqrt((X - circles(j,1))^2 + (Y - circles(j,2))^2);
            Rj = circles(j,3);
            if dist_centers < (R + Rj) || ...
               dist_centers + R < Rj || ...
               dist_centers + Rj < R
                collision = true;
                break;
            end
        end
        
        if ~collision
            circles(i, :) = [X, Y, R];
            i = i + 1;
        end
    end
end
