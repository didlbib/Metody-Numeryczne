function [A,b,U,T,w,x,r_norm,iteration_count] = solve_Gauss_Seidel()
% solve_Gauss_Seidel – implementacja metody Gaussa-Seidla
%
% A - macierz z równania macierzowego A * x = b
% b - wektor prawej strony równania macierzowego A * x = b
% U - macierz trójkątna górna, która zawiera wszystkie elementy macierzy A powyżej głównej diagonalnej,
% T - macierz trójkątna dolna równa A - U
% w - wektor pomocniczy w = T\b (dla x = 0)
% x - rozwiązanie równania macierzowego
% r_norm - wektor norm residuum kolejnych przybliżeń rozwiązania; norm(A*x-b)
% iteration_count - liczba iteracji potrzebnych do osiągnięcia dokładności

% 1. Wygenerowanie danych wejściowych
N = randi([5000, 8000]);         % Losowy rozmiar macierzy
[A, b] = generate_matrix(N);     % Generowanie macierzy A i wektora b

% 2. Rozkład macierzy A na składowe
D = diag(diag(A));               % Macierz diagonalna
L = tril(A, -1);                 % Macierz dolna (poniżej diagonali)
U = triu(A, 1);                  % Macierz górna (powyżej diagonali)
T = D + L;                       % Macierz T = D + L

% 3. Inicjalizacja
x = ones(N, 1);                  % Początkowe przybliżenie
r = A * x - b;                   
r_norm = norm(r);               % Norma residuum początkowego
inorm = r_norm;
iteration_count = 0;

% 4. Wektor pomocniczy w
w = T \ b;

% 5. Iteracje metody Gaussa-Seidla
while (inorm > 1e-12 && iteration_count < 1000)
    x = T \ (b - U * x);        % Wydajna forma iteracji
    r = A * x - b;
    inorm = norm(r);
    r_norm = [r_norm, inorm];
    iteration_count = iteration_count + 1;
end

% 6. Wykres logarytmiczny norm residuum
figure;
semilogy(0:iteration_count, r_norm, '-o', 'LineWidth', 2);
xlabel('Liczba iteracji');
ylabel('Norma residuum');
title('Metoda Gaussa-Seidla');
grid on;

% 7. Zapis wykresu do pliku
print('zadanie5.png', '-dpng');

end
