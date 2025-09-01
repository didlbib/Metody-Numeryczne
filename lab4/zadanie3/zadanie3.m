[xvec, xdif, xsolution, ysolution, iterations] = impedance_secant();
disp(['xsolution = ', num2str(xsolution)]);
disp(['ysolution = ', num2str(ysolution)]);
disp(['iterations = ', num2str(iterations)]);
saveas(gcf, 'zadanie3.png');
