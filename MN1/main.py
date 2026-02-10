import pandas as pd
import matplotlib.pyplot as plt
import numpy as np


df = pd.read_csv('MSFT.csv')


gotowka = 1000
liczba_akcji = 0


def EMA(data, period):
    return data.ewm(span=period, adjust=False).mean()


macd_line = EMA(df['Close'], 12) - EMA(df['Close'], 26)
signal_line = EMA(macd_line, 9)
histogram = macd_line - signal_line


buy_signals = []
sell_signals = []

def buy(price):
    global gotowka, liczba_akcji
    while gotowka >= price:
        gotowka -= price
        liczba_akcji += 1


def sell(price):
    global gotowka, liczba_akcji
    while liczba_akcji > 0:
        gotowka += price
        liczba_akcji -= 1


for i in range(1, len(histogram)):
    if histogram[i] > 0 and histogram[i - 1] < 0:  # Przecięcie sygnału w górę -> Kupno
        buy_signals.append((i, df['Close'][i]))
        buy(df['Close'][i])
    elif histogram[i] < 0 and histogram[i - 1] > 0:  # Przecięcie sygnału w dół -> Sprzedaż
        sell_signals.append((i, df['Close'][i]))
        sell(df['Close'][i])

# Wykresy transakcji
fig, ax = plt.subplots(2, 1, figsize=(12, 12))

# Wykres 1
ax[0].plot(df['Close'], label='Cena zamknięcia', color='blue', alpha=0.7)
ax[0].plot(macd_line, label='MACD', color='green')
ax[0].plot(signal_line, label='Sygnał', color='red')
ax[0].bar(range(len(histogram)), histogram, label='Histogram', color='orange', alpha=0.5)

# Oznaczenie punktów kupna i sprzedaży
for i, buy in enumerate(buy_signals):
    ax[0].scatter(buy[0], buy[1], marker='^', color='green', label='Kupno', s=100)

for i, sell in enumerate(sell_signals):
    ax[0].scatter(sell[0], sell[1], marker='v', color='red', label='Sprzedaż', s=100)

ax[0].legend()
ax[0].grid()
ax[0].set_title('Wykres 1: Transakcje Kupna/Sprzedaży - MACD')

# Wykres 2 - Zmieniamy zakres, aby pokazać inną transakcję
ax[1].plot(df['Close'], label='Cena zamknięcia', color='blue', alpha=0.7)
ax[1].plot(macd_line, label='MACD', color='green')
ax[1].plot(signal_line, label='Sygnał', color='red')
ax[1].bar(range(len(histogram)), histogram, label='Histogram', color='orange', alpha=0.5)

# Oznaczenie punktów kupna i sprzedaży
for i, buy in enumerate(buy_signals[10:20]):  # Przykładowo druga transakcja
    ax[1].scatter(buy[0], buy[1], marker='^', color='green', label='Kupno', s=100)

for i, sell in enumerate(sell_signals[10:20]):
    ax[1].scatter(sell[0], sell[1], marker='v', color='red', label='Sprzedaż', s=100)

ax[1].legend()
ax[1].grid()
ax[1].set_title('Wykres 2: Druga transakcja Kupna/Sprzedaży - MACD')

plt.show()
