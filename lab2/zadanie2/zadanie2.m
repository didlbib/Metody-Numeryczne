clear all
close all
format compact

% Maksymalna liczba okręgów
n_max = 200;

% Wywołanie funkcji generującej okręgi i obliczającej circle_areas
[circle_areas, circles, a, b, r_max] = generate_circles(n_max);

% (Opcjonalnie) sprawdzenie rozmiaru wektora
disp(['Długość wektora circle_areas: ', num2str(length(circle_areas))]);
disp(['Maksymalne pokrycie: ', num2str(max(circle_areas)), '%']);
