%Napisz skrypt który sprawdza działanie benchmark_solve_direct dla argumentu vN = 1000:1000:8000;


% Zakres wartości N
vN = 1000:1000:8000;

% Uruchomienie funkcji benchmark_solve_direct
disp('Rozpoczynam pomiar czasu dla różnych rozmiarów macierzy...');
[A, b, x, vec_time_direct] = benchmark_solve_direct(vN);

disp('Obliczenia zakończone. Wykres zapisano do zadanie2.png');
