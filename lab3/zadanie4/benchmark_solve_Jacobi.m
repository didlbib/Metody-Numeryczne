function [A,b,x,vec_loop_times,vec_iteration_count] =...
        benchmark_solve_Jacobi(vN)
% Pomiar wydajności metody Jacobiego dla length(vN) równań macierzowych,
% przy czym liczba zmiennych i-tego równania wynosi vN(i).
% A - tablica komórkowa zawierająca zestaw macierzy A do równania macierzowego
%       A{i}*x{i}=b{i}, gdzie size(A{i},1) = vN(i)
% b - tablica komórkowa prawych stron równań A{i}*x{i}=b{i}
% x - tablica komórkowa z rozwiązaniami równań A{i}*x{i}=b{i}
% vec_loop_times(i) - czas wyznaczenia i-tego rozwiązania metodą Jacobiego
% vec_iterations_count(i) - liczba iteracji wykonana przy wyznaczeniu
%       i-tego rozwiązania metodą Jacobiego


vec_loop_times = zeros(1,length(vN));
vec_iteration_count = zeros(1,length(vN));

for i=1:length(vN)
    N = vN(i);

    [A{i},b{i}] = generate_matrix(N);

    % Wyodrębnienie macierzy D, L, U
     D = diag(diag(A{i}));    
        L = tril(A{i}, -1);      
        U = triu(A{i}, 1); 

         % Obliczenie macierzy iteracyjnej M i wektora w
        M = -D \ (L + U);
        w = D \ b{i};

    x{i} = ones(N,1);


    %%%%%%%%

% Obliczenie początkowej normy residuum
        inorm = norm(A{i} * x{i} - b{i});
    iteration_count = 0;
    %inorm = 1e22;
    tic;
    while(inorm>1e-12 && iteration_count<1000)
        x_new = M * x{i} + w;
            x{i} = x_new;
        iteration_count = iteration_count+1;
          inorm = norm(A{i} * x{i} - b{i});
    end
    vec_loop_times(i) = toc;
    vec_iteration_count(i) = iteration_count;
end

 figure;

    % Wykres górny: czas obliczeń vs rozmiar macierzy
    subplot(2,1,1);
    plot(vN, vec_loop_times, '-o', 'LineWidth', 2);
    xlabel('Rozmiar macierzy N');
    ylabel('Czas obliczeń [s]');
    title('Czas obliczeń metody Jacobiego w zależności od rozmiaru macierzy');
    grid on;

    % Wykres dolny: liczba iteracji vs rozmiar macierzy
    subplot(2,1,2);
    plot(vN, vec_iteration_count, '-o', 'LineWidth', 2);
    xlabel('Rozmiar macierzy N');
    ylabel('Liczba iteracji');
    title('Liczba iteracji metody Jacobiego w zależności od rozmiaru macierzy');
    grid on;

    
    print('zadanie4.png', '-dpng');

end