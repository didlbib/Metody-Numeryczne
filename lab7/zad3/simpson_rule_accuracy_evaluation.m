function [ft_5, integral_1000, Nt, integration_error] = simpson_rule_accuracy_evaluation()
    % Funkcja służy do numerycznego obliczania całki oznaczonej metodą Simpsona
    % z funkcji gęstości prawdopodobieństwa awarii urządzenia elektronicznego.
    % Jej celem jest porównanie dokładności obliczeń
    % w zależności od liczby zastosowanych podprzedziałów całkowania.
    %
    % ft_5 – wartość funkcji gęstości prawdopodobieństwa obliczona dla t = 5.
    %
    % integral_1000 – przybliżona wartość całki oznaczonej na przedziale [0, 5]
    %   wyznaczona metodą Simpsona dla liczby podprzedziałów wynoszącej 1000.
    %
    % integration_error – wektor zawierający błędy bezwzględne numerycznego
    %   wyznaczenia wartości całki oznaczonej. Wartość integration_error(1,i)
    %   oznacza błąd obliczenia całki dla Nt(1,i) podprzedziałów:
    %   integration_error(1, i) = abs(integral_approximation - reference_value),
    %   gdzie reference_value to wzorcowa wartość całki.
    %
    % Nt – wektor wierszowy zawierający liczby podprzedziałów całkowania,
    %   dla których wyznaczane są przybliżenia całki i obliczany jest błąd.      

    reference_value = 0.0473612919396179; % wartość referencyjna całki

    % Granice całkowania
    a = 0.0;
    b = 5.0;

    % Obliczenie ft_5: wartość funkcji gęstości prawdopodobieństwa dla t = 5.
    ft_5 = failure_density_function(b); % b jest równe 5

    % Obliczenie integral_1000: przybliżona wartość całki dla N_k_for_1000 "głównych" podprzedziałów
    N_k_for_1000 = 1000; % Liczba "głównych" podprzedziałów k (ze wzoru 13)
    % Węzły dla tych k głównych podprzedziałów: X0, X1, ..., Xk
    x_coarse_nodes_for_1000 = linspace(a, b, N_k_for_1000 + 1);
    integral_1000 = simpson_rule(x_coarse_nodes_for_1000);

    % Wektor liczb "głównych" podprzedziałów (k) do analizy dokładności
    Nt = 5:50:10^4; 
    % Prealokacja wektora na błędy całkowania (jako wektor wierszowy)
    integration_error = zeros(1, length(Nt));

    % Pętla obliczająca błąd całkowania dla różnych liczb "głównych" podprzedziałów k
    for i = 1:length(Nt)
        current_k_subintervals = Nt(i); % k ze wzoru (13)
        % Definiowanie węzłów X0, ..., Xk dla bieżącej liczby głównych podprzedziałów
        x_iter_coarse_nodes = linspace(a, b, current_k_subintervals + 1);
        
        % Obliczenie przybliżonej wartości całki
        integral_approximation_iter = simpson_rule(x_iter_coarse_nodes);
        
        % Obliczenie błędu bezwzględnego względem podanej wartości referencyjnej
        integration_error(i) = abs(integral_approximation_iter - reference_value);
    end

    % Generowanie wykresu
    hFig = figure('Visible','off'); % 'Visible','off' dla środowisk bez GUI (np. MATLAB Grader)
    loglog(Nt, integration_error, '-o'); 
    
    xlabel('Liczba podprzedzialow Nt (k ze wzoru 13)');
    ylabel('Blad calkowania |I_{approx} - I_{ref}|');
    title('Zaleznosc bledu calkowania (metoda Simpsona) od liczby podprzedzialow');
    grid on;
    
    % Zapisanie wykresu do pliku PNG
    saveas(hFig, 'zadanie3.png');
    % close(hFig); % Opcjonalnie, jeśli figura ma być zamknięta po zapisie
end


function integral_approximation = simpson_rule(x_coarse_nodes)
    % x_coarse_nodes (X0, X1, ..., Xk) definiują k "głównych" podprzedziałów.
    % Funkcja implementuje metodę Simpsona zgodnie ze wzorem (13) ze slajdu 19.
    % Wzór (13): całka ≈ (Δx/6) * Σ_{i=1 do k} [f(x_i) + 4f((x_{i+1}+x_i)/2) + f(x_{i+1})]
    % gdzie x_i, x_{i+1} to końce jednego z k głównych podprzedziałów, a Δx to jego szerokość.
    % Jest to równoważne złożonej regule Simpsona 1/3 zastosowanej do 2k "drobnych" podprzedziałów.

    k = length(x_coarse_nodes) - 1; % Liczba głównych podprzedziałów

    if k < 1 % Obejmuje przypadki: 0 węzłów, 1 węzeł (brak przedziału)
        integral_approximation = 0.0;
        return;
    end
    
    a = x_coarse_nodes(1); % Początek zakresu całkowania
    b = x_coarse_nodes(end); % Koniec zakresu całkowania

    % Złożona reguła Simpsona 1/3 wymaga parzystej liczby "drobnych" podprzedziałów.
    % Stosując wzór (13) dla k głównych podprzedziałów, efektywnie tworzymy 2k drobnych podprzedziałów.
    N_fine_subintervals = 2 * k; % Liczba drobnych podprzedziałów (zawsze parzysta dla k >= 1)

    % Generujemy węzły dla tych 2k drobnych podprzedziałów:
    % x_fine_nodes będą to punkty: X0, M0, X1, M1, ..., X_{k-1}, M_{k-1}, Xk
    % gdzie Xi to punkty z x_coarse_nodes, a Mi to środki przedziałów [Xi, X_{i+1}].
    x_fine_nodes = linspace(a, b, N_fine_subintervals + 1);
    h_fine = (b - a) / N_fine_subintervals; % Szerokość jednego drobnego podprzedziału

    y_values_fine = failure_density_function(x_fine_nodes);

    % Suma dla złożonej reguły Simpsona 1/3:
    % (h_fine/3) * [y0 + 4y1 + 2y2 + ... + 2y_{N-2} + 4y_{N-1} + y_N]
    % (gdzie N = N_fine_subintervals, a y_i = y_values_fine(i+1) )
    
    % y0 (czyli y_values_fine(1)) oraz y_N (czyli y_values_fine(N_fine_subintervals + 1))
    current_sum = y_values_fine(1) + y_values_fine(N_fine_subintervals + 1);
    
    % Suma składników mnożonych przez 4: y_values_fine(2), y_values_fine(4), ..., y_values_fine(N_fine_subintervals)
    % (są to wartości funkcji w środkach M_i głównych podprzedziałów)
    % Indeksy w y_values_fine: 2, 4, ..., N_fine_subintervals (które jest 2k)
    current_sum = current_sum + 4 * sum(y_values_fine(2:2:N_fine_subintervals));
    
    % Suma składników mnożonych przez 2: y_values_fine(3), y_values_fine(5), ..., y_values_fine(N_fine_subintervals - 1)
    % (są to wartości funkcji w punktach X_i, które są wewnętrznymi końcami głównych podprzedziałów)
    % Ta część sumy istnieje tylko jeśli N_fine_subintervals > 2 (czyli k > 1).
    % Indeksy w y_values_fine: 3, 5, ..., N_fine_subintervals-1 (czyli 2k-1)
    if N_fine_subintervals > 2 % Equivalent to k > 1 (if k=1, N_fine_subintervals=2, this sum is empty)
        current_sum = current_sum + 2 * sum(y_values_fine(3:2:N_fine_subintervals - 1));
    end
            
    integral_approximation = current_sum * (h_fine / 3.0);
end

function ft = failure_density_function(t)
    % Zwraca wartości funkcji gęstości prawdopodobieństwa wystąpienia awarii
    % urządzenia elektronicznego dla zadanych wartości czasu t.
    % Funkcja ta jest identyczna jak w zadaniu 1 i 2, opiera się na
    % rozkładzie normalnym N(mu=10, sigma=3).
    % Wzór (1) z ogólnego opisu laboratorium (PDF, str. 1, sekcja 2):
    % f(t) = (1 / (sigma*sqrt(2*pi))) * exp(-(t-mu)^2 / (2*sigma^2))

    sigma = 3.0;
    mu = 10.0;
    
    coeff = 1.0 / (sigma * sqrt(2.0 * pi));
    % Należy zapewnić, że (t-mu) jest obliczane przed potęgowaniem, jeśli t jest wektorem
    % ((t - mu).^2) jest poprawne dla działania element po elemencie.
    exponent_numerator = -((t - mu).^2); 
    exponent_denominator = 2.0 * sigma^2;
    
    ft = coeff .* exp(exponent_numerator ./ exponent_denominator);
end