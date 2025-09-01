function [rand_counts, counts_mean, circles, a, b, r_max] = generate_circles(n_max)
    % Wylosowanie wymiarów prostokąta i maksymalnego promienia
    a = 150 + (250 - 150) * rand;
    b = 50 + (100 - 50) * rand;
    r_max = 20 + (50 - 20) * rand;
    
    circles = zeros(n_max, 3);
    rand_counts = zeros(1, n_max);  % liczba losowań dla każdego koła
    counts_mean = zeros(1, n_max);  % średnia liczba losowań do momentu k-tego koła
    
    i = 1;
    while i <= n_max
        trial_count = 0; % licznik prób dla tego koła
        success = false;
        
        while ~success
            trial_count = trial_count + 1;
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
                rand_counts(i) = trial_count;
                success = true;
            end
        end
        
        counts_mean(i) = mean(rand_counts(1:i));
        i = i + 1;
    end
    
    % Tworzenie wykresu
    figure;
    subplot(2,1,1);
    plot(rand_counts, 'r-', 'LineWidth', 1.5);
    title('Liczba losowań dla każdego okręgu');
    xlabel('Numer okręgu');
    ylabel('Liczba losowań');
    grid on;

    subplot(2,1,2);
    plot(counts_mean, 'b-', 'LineWidth', 1.5);
    title('Średnia liczba losowań do danego etapu');
    xlabel('Numer okręgu');
    ylabel('Średnia liczba losowań');
    grid on;
    
    % Zapis wykresu do pliku
    saveas(gcf, 'zadanie3.png');
end
