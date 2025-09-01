% Skrypt wywołujący benchmark_solve_Jacobi dla różnych rozmiarów macierzy
clc; clear; close all;

% Zakres rozmiarów macierzy
vN = 1000:1000:8000;

% Uruchomienie funkcji benchmark_solve_Jacobi
[A, b, x, vec_loop_times, vec_iteration_count] = benchmark_solve_Jacobi(vN);
