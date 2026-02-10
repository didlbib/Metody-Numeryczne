import numpy as np
import pandas as pd
import matplotlib.pyplot as plt


def calculate_ema(data, period):
    """Oblicza wykładniczą średnią kroczącą (EMA)."""
    alpha = 2 / (period + 1)
    ema = np.zeros_like(data)
    ema[period - 1] = np.mean(data[:period])  # Początkowa wartość EMA
    for i in range(period, len(data)):
        ema[i] = alpha * data[i] + (1 - alpha) * ema[i - 1]
    return ema


def calculate_macd(data):
    """Oblicza wskaźnik MACD oraz linię sygnału."""
    ema12 = calculate_ema(data, 12)
    ema26 = calculate_ema(data, 26)
    macd = ema12 - ema26
    signal = calculate_ema(macd, 9)
    return macd, signal


def simulate_trading(prices, macd, signal):
    """Symulacja strategii handlowej na podstawie MACD."""
    cash = 0
    shares = 1000
    portfolio_value = []
    transactions = []
    positions = []

    for i in range(1, len(prices)):
        if macd[i - 1] < signal[i - 1] and macd[i] >= signal[i]:  # Kupno
            cash -= prices[i] * shares
            transactions.append(('buy', i, prices[i]))
            positions.append((i, prices[i], 'buy'))
        elif macd[i - 1] > signal[i - 1] and macd[i] <= signal[i]:  # Sprzedaż
            cash += prices[i] * shares
            transactions.append(('sell', i, prices[i]))
            positions.append((i, prices[i], 'sell'))
        portfolio_value.append(cash + shares * prices[i])

    return cash + shares * prices[-1], portfolio_value, transactions, positions



data = pd.read_csv('MSFT.csv')
prices = data['Close'].values
macd, signal = calculate_macd(prices)


final_value, portfolio_values, transactions, positions = simulate_trading(prices, macd, signal)


plt.figure(figsize=(12, 6))
plt.plot(portfolio_values, label='Wartość portfela')
plt.xlabel('Dzień')
plt.ylabel('Wartość')
plt.legend()
plt.title('Zmiana wartości portfela w czasie')
plt.show()


plt.figure(figsize=(12, 6))
plt.plot(macd, label='MACD', color='blue')
plt.plot(signal, label='SIGNAL', color='red')
for pos in positions:
    if pos[2] == 'buy':
        plt.scatter(pos[0], pos[1], color='green', marker='^',
                    label='Kupno' if 'Kupno' not in plt.gca().get_legend_handles_labels()[1] else "")
    else:
        plt.scatter(pos[0], pos[1], color='red', marker='v',
                    label='Sprzedaż' if 'Sprzedaż' not in plt.gca().get_legend_handles_labels()[1] else "")
plt.xlabel('Dzień')
plt.ylabel('Wartość')
plt.legend()
plt.title('MACD, SIGNAL i punkty transakcji')
plt.show()


profit_trades = sum(1 for t in transactions if t[0] == 'sell' and t[2] > transactions[transactions.index(t) - 1][2])
loss_trades = len(transactions) // 2 - profit_trades
print(f'Końcowa wartość portfela: {final_value}')
print(f'Zyskowne transakcje: {profit_trades}, Stratne transakcje: {loss_trades}')
