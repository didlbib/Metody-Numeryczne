function [ft_5, integral_1000, Nt, integration_error] = midpoint_rule_accuracy_evaluation()
    % Funkcja sluzy do numerycznego obliczania calki oznaczonej metoda prostokatow
    % (wariant z punktem srodkowym) z funkcji gestosci prawdopodobienstwa awarii
    % urzadzenia elektronicznego. Jej celem jest porownanie dokladnosci obliczen
    % w zaleznosci od liczby zastosowanych podprzedzialow calkowania.

   

    reference_value = 0.0473612919396179; % wartosc wzorcowa calki na przedziale [0, 5]

    % Obliczenie ft_5: wartosc funkcji gestosci prawdopodobienstwa dla t = 5.
    % Uzywamy failure_density_function, ktora teraz implementuje rozklad normalny N(mu=10, sigma=3).
    ft_5 = failure_density_function(5.0); 
    % Oczekiwana wartosc dla N(10,3) w t=5:
    % f(5) = (1/(3*sqrt(2*pi))) * exp(-(5-10)^2 / (2*3^2)) approx 0.03316095011

    % Obliczenie integral_1000: przyblizona wartosc calki dla N=1000 podprzedzialow
    N_for_1000 = 1000; 
    % Przedzial calkowania [0, 5]
    a = 0.0; % dolna granica calkowania
    b = 5.0; % gorna granica calkowania
    x_nodes_for_1000 = linspace(a, b, N_for_1000 + 1);
    integral_1000 = midpoint_rule(x_nodes_for_1000, a, b); % Przekazanie granic a, b

    % Wektor liczb podprzedzialow do analizy dokladnosci
    Nt = 5:50:10^4;
    % Prealokacja wektora na bledy calkowania
    integration_error = zeros(1, length(Nt));

    % Petla obliczajaca blad calkowania dla roznych liczb podprzedzialow
    for i = 1:length(Nt)
        current_num_subintervals = Nt(i);
        % Definiowanie wezlow dla biezacej liczby podprzedzialow
        x_iter_nodes = linspace(a, b, current_num_subintervals + 1);
        
        % Obliczenie przyblizonej wartosci calki
        integral_approximation_iter = midpoint_rule(x_iter_nodes, a, b); % Przekazanie granic a, b
        
        % Obliczenie bledu bezwzglednego wzgledem podanej wartosci referencyjnej
        integration_error(1, i) = abs(integral_approximation_iter - reference_value);
    end

    % Generowanie wykresu
    hFig = figure('Visible','off'); % 'Visible','off' dla srodowisk bez GUI (np. MATLAB Grader)
    loglog(Nt, integration_error, '-o'); 
    
    xlabel('Liczba podprzedzialow N_t');
    ylabel('Blad calkowania |I_{approx} - I_{ref}|');
    title('Zaleznosc bledu calkowania (metoda prostokatow) od liczby podprzedzialow');
    grid on;
    
    % Zapisanie wykresu do pliku PNG
    saveas(hFig, 'zadanie1.png');
    % close(hFig); % Zamkniecie figury po zapisaniu, jesli konieczne
end


function integral_approximation = midpoint_rule(x_nodes, a, b)
    % Oblicza przyblizona wartosc calki oznaczonej z funkcji gestosci
    % prawdopodobienstwa (failure_density_function) przy uzyciu
    % metody prostokatow (ang. midpoint rule), zgodnie ze wzorem (9) ze slajdu 15.
    % x_nodes – wektor rosnacych wartosci okreslajacych konce podprzedzialow calkowania.
    % a, b - granice calkowania, uzywane do obliczenia Delta_x (h_step)

    num_subintervals = length(x_nodes) - 1; 

    if num_subintervals < 1
        integral_approximation = 0.0; 
        return;
    end

    % Szerokosc kazdego podprzedzialu (Delta x ze wzoru (9) lub (7) ze slajdu 15)
    % h_step = (b-a) / num_subintervals; % Bardziej ogolne, jesli x_nodes nie sa z linspace
    % Poniewaz x_nodes sa z linspace, szerokosci sa rowne:
    h_step = x_nodes(2) - x_nodes(1); 

    % Punkty srodkowe podprzedzialow ( (x_i + x_{i+1}) / 2 ze wzoru (9) )
    % x_nodes(1:num_subintervals) to x_i (poczatek i-tego przedzialu, indeksujac przedzialy od 1 do k)
    % x_nodes(2:(num_subintervals+1)) to x_{i+1} (koniec i-tego przedzialu)
    midpoints = (x_nodes(1:num_subintervals) + x_nodes(2:(num_subintervals+1))) / 2.0;
    
    % Wartosci funkcji w punktach srodkowych
    f_values_at_midpoints = failure_density_function(midpoints);
    
    % Suma f(srodek_i) * delta_x
    integral_approximation = h_step * sum(f_values_at_midpoints);
end

function ft_output = failure_density_function(t_input)
    % Zwraca wartosci funkcji gestosci prawdopodobienstwa wystapienia awarii
    % urzadzenia elektronicznego dla zadanych wartosci czasu t_input.
    % Implementacja wzoru (1) z opisu ogolnego laboratorium (PDF, sekcja 2):
    % f(t) = (1 / (sigma*sqrt(2*pi))) * exp(-(t-mu)^2 / (2*sigma^2))
    % gdzie sigma = 3, mu = 10.
    % Ta funkcja jest uzywana, poniewaz wartosc reference_value calki
    % odpowiada calce z tej funkcji na przedziale [0, 5].

    sigma = 3.0;
    mu = 10.0;
    
    % Uzycie .0 do jawnego zdefiniowania stalych jako zmiennoprzecinkowych
    % oraz operatorow element-wise (.*, ./, .^) dla obslugi wektorow t_input.
    coeff = 1.0 / (sigma * sqrt(2.0 * pi));
    exponent_numerator = -((t_input - mu).^2); % (t-mu)^2, element-wise
    exponent_denominator = 2.0 * sigma^2;
    
    ft_output = coeff .* exp(exponent_numerator ./ exponent_denominator);
end