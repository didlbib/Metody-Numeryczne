function [circle_areas, circles, a, b, r_max] = generate_circles(n_max)
    % Wylosowanie wymiarów prostokąta i maksymalnego promienia
    a = 150 + (250 - 150) * rand;
    b = 50 + (100 - 50) * rand;
    r_max = 20 + (50 - 20) * rand;
    
    circles = zeros(n_max, 3);
    areas = zeros(n_max, 1); % pola kolejnych kół

    i = 1;
    while i <= n_max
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
            areas(i) = pi * R^2;
            i = i + 1;
        end
    end
    
    % Obliczenie skumulowanego stosunku sumy pól kół do pola prostokąta
    sum_areas = cumsum(areas);
    rectangle_area = a * b;
    circle_areas = (sum_areas / rectangle_area) * 100;
    
    % Rysowanie wykresu
    figure;
    plot(circle_areas, 'b-', 'LineWidth', 1.5);
    xlabel('Liczba dodanych kół');
    ylabel('Pokrycie [%]');
    title('Skumulowane pokrycie powierzchni prostokąta przez koła');
    grid on;
    
    % Zapis wykresu do pliku
    saveas(gcf, 'zadanie2.png');
end
