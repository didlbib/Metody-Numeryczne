function [ft_5, integral_1000, Nt, integration_error] = trapezoidal_rule_accuracy_evaluation()
    % Funkcja służy do numerycznego obliczania całki oznaczonej metodą trapezów
    % z funkcji gęstości prawdopodobieństwa awarii urządzenia elektronicznego.
    % Jej celem jest porównanie dokładności obliczeń
    % w zależności od liczby zastosowanych podprzedziałów całkowania.
    %
    % ft_5 – wartość funkcji gęstości prawdopodobieństwa obliczona dla t = 5.
    %
    % integral_1000 – przybliżona wartość całki oznaczonej na przedziale [0, 5]
    %   wyznaczona metodą trapezów dla liczby podprzedziałów wynoszącej 1000.
    %
    % integration_error – wektor zawierający błędy bezwzględne numerycznego
    %   wyznaczenia wartości całki oznaczonej. Wartość integration_error(1,i)
    %   oznacza błąd obliczenia całki dla Nt(1,i) podprzedziałów:
    %   integration_error(1, i) = abs(integral_approximation - reference_value),
    %   gdzie reference_value to wzorcowa wartość całki.
    %
    % Nt – wektor wierszowy zawierający liczby podprzedziałów całkowania,
    %   dla których wyznaczane są przybliżenia całki i obliczany jest błąd.

    reference_value = 0.0473612919396179; % wartość wzorcowa całki

    % Granice całkowania
    a = 0.0;
    b = 5.0;

    % Obliczenie ft_5: wartość funkcji gęstości prawdopodobieństwa dla t = 5.
    ft_5 = failure_density_function(b); % b jest równe 5

    % Obliczenie integral_1000: przybliżona wartość całki dla N=1000 podprzedziałów
    N_subintervals_for_1000 = 1000;
    % Liczba węzłów = liczba podprzedziałów + 1
    x_nodes_for_1000 = linspace(a, b, N_subintervals_for_1000 + 1);
    integral_1000 = trapezoidal_rule(x_nodes_for_1000);

    % Wektor liczb podprzedziałów do analizy dokładności
    Nt = 5:50:10^4;
    % Prealokacja wektora na błędy całkowania (jako wektor wierszowy)
    integration_error = zeros(1, length(Nt));

    % Pętla obliczająca błąd całkowania dla różnych liczb podprzedziałów
    for i = 1:length(Nt)
        current_num_subintervals = Nt(i);
        % Definiowanie węzłów dla bieżącej liczby podprzedziałów
        % Liczba węzłów = liczba podprzedziałów + 1
        x_iter_nodes = linspace(a, b, current_num_subintervals + 1);
        
        % Obliczenie przybliżonej wartości całki
        integral_approximation_iter = trapezoidal_rule(x_iter_nodes);
        
        % Obliczenie błędu bezwzględnego względem podanej wartości referencyjnej
        integration_error(i) = abs(integral_approximation_iter - reference_value);
    end

    % Generowanie wykresu
    hFig = figure('Visible','off'); % 'Visible','off' dla środowisk bez GUI (np. MATLAB Grader)
    loglog(Nt, integration_error, '-o'); 
    
    xlabel('Liczba podprzedzialow N_t');
    ylabel('Blad calkowania |I_{approx} - I_{ref}|');
    title('Zaleznosc bledu calkowania (metoda trapezow) od liczby podprzedzialow');
    grid on;
    
    % Zapisanie wykresu do pliku PNG
    saveas(hFig, 'zadanie2.png');
    % close(hFig); % Opcjonalnie, jeśli figura ma być zamknięta po zapisie
end


function integral_approximation = trapezoidal_rule(x_nodes)
    % Oblicza przybliżoną wartość całki oznaczonej z funkcji gęstości
    % prawdopodobieństwa (failure_density_function) przy użyciu
    % metody trapezów.
    %
    % x_nodes – wektor rosnących wartości określających końce podprzedziałów całkowania.
    %     Dla n-elementowego wektora x_nodes zdefiniowanych jest n−1 podprzedziałów
    %     całkowania: [x_nodes(1), x_nodes(2)], ..., [x_nodes(n−1), x_nodes(n)].
    %
    % integral_approximation – przybliżona wartość całki oznaczonej

    num_points = length(x_nodes);
    if num_points < 2 % Potrzebne są co najmniej dwa punkty do utworzenia jednego przedziału
        integral_approximation = 0.0;
        return;
    end
    
    % Szerokość każdego podprzedziału (Delta x ze wzoru (11) slajd 17)
    % Zakładamy, że x_nodes jest wynikiem linspace, więc szerokości są równe.
    h_step = x_nodes(2) - x_nodes(1); 
    % num_subintervals = num_points - 1;
    % Alternatywnie, bardziej ogólnie: h_step = (x_nodes(end) - x_nodes(1)) / num_subintervals;
    % Dla linspace obie metody dadzą to samo.

    % Wartości funkcji w węzłach
    y_values = failure_density_function(x_nodes);
    
    % Wzór złożonej metody trapezów (composite trapezoidal rule):
    % Integral = (h/2) * [y_0 + 2*y_1 + 2*y_2 + ... + 2*y_{N-1} + y_N]
    % gdzie y_i = f(x_nodes(i+1)) dla i=0..N (przy N podprzedziałach, N+1 punktach)
    % W MATLABie, y_values(1) to y_0, y_values(end) to y_N.
    % Suma wewnętrznych wartości funkcji (od y_1 do y_{N-1})
    % y_values(2:end-1) odpowiada y_1, ..., y_{N-1}
    
    % Jeśli jest tylko jeden podprzedział (num_points = 2), y_values(2:end-1) będzie pusty,
    % a sum() pustego wektora to 0, co jest poprawne dla wzoru.
    sum_internal_y = sum(y_values(2:end-1));
    
    integral_approximation = (h_step / 2.0) * (y_values(1) + 2.0 * sum_internal_y + y_values(end));
end

function ft = failure_density_function(t)
    % Zwraca wartości funkcji gęstości prawdopodobieństwa wystąpienia awarii
    % urządzenia elektronicznego dla zadanych wartości czasu t.
    % Funkcja ta jest identyczna jak w zadaniu 1 i opiera się na
    % rozkładzie normalnym N(mu=10, sigma=3), co wynika z wartości reference_value.
    % Wzór (1) z ogólnego opisu laboratorium (PDF, str. 1, sekcja 2):
    % f(t) = (1 / (sigma*sqrt(2*pi))) * exp(-(t-mu)^2 / (2*sigma^2))
    %
    % t – wektor lub skalar wartości czasu (wyrażonych w latach).
    % ft – wektor lub skalar wartości funkcji gęstości prawdopodobieństwa.

    sigma = 3.0;
    mu = 10.0;
    
    % Użycie .0 do jawnego zdefiniowania stałych jako zmiennoprzecinkowych
    % oraz operatorów element-wise (.*, ./, .^) dla obsługi wektorów t.
    coeff = 1.0 / (sigma * sqrt(2.0 * pi));
    exponent_numerator = -((t - mu).^2); % (t-mu)^2, obliczane element-wise
    exponent_denominator = 2.0 * sigma^2;
    
    ft = coeff .* exp(exponent_numerator ./ exponent_denominator);
end