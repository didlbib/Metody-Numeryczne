function plot_circles(a, b, circles)
    figure;
    hold on;
    axis equal;
    axis([0 a 0 b]);
    
    n = size(circles, 1);
    for i = 1:n
        plot_circle(circles(i, 1), circles(i, 2), circles(i, 3));
        pause(0.05); % Opcjonalnie - by widzieć proces rysowania
    end
end
