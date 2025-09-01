clear all
close all
format compact

% Maksymalna liczba okręgów
n_max = 200;

% Wywołanie funkcji generującej
[rand_counts, counts_mean, circles, a, b, r_max] = generate_circles(n_max);

% (Opcjonalnie) wyświetlenie podstawowych informacji
disp(['Średnia liczba losowań (dla wszystkich okręgów): ', num2str(mean(rand_counts))]);
disp(['Maksymalna liczba losowań dla jednego okręgu: ', num2str(max(rand_counts))]);
