[xvec, xdif, xsolution, ysolution, iterations] = impedance_bisection();
disp(['xsolution = ', num2str(xsolution)]);
disp(['ysolution = ', num2str(ysolution)]);
disp(['iterations = ', num2str(iterations)]);
saveas(gcf, 'zadanie2.png');  % Zapis wykresu do pliku
