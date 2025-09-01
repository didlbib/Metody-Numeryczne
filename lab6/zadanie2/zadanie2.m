% zadanie2.m
% Skrypt startowy do zadania 2 – aproksymacja wielomianowa i RMSE

clear; clc; close all;

% Wywołanie funkcji calculate_rmse
[dates, y, rmse_values, M, c, ya] = calculate_rmse();

% Zapis wykresu do pliku PNG
% Pobieramy aktualną figurę i zapisujemy
saveas(gcf, 'zadanie2.png');
