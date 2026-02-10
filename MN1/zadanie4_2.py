import pandas as pd
import matplotlib.pyplot as plt


df = pd.read_csv('MSFT.csv')


def EMA(data, period):
    return data.ewm(span=period, adjust=False).mean()


df['MACD'] = EMA(df['Close'], 12) - EMA(df['Close'], 26)
df['Signal'] = EMA(df['MACD'], 9)
df['Histogram'] = df['MACD'] - df['Signal']


buy_signals = []
sell_signals = []

for i in range(1, len(df)):
    if df['Histogram'][i] > 0 and df['Histogram'][i - 1] < 0:
        buy_signals.append((i, df['Close'][i]))
    elif df['Histogram'][i] < 0 and df['Histogram'][i - 1] > 0:
        sell_signals.append((i, df['Close'][i]))


kupno = buy_signals[1]
sprzedaz = sell_signals[1]

# **1. Wykres kupna i sprzedaży
plt.figure(figsize=(12, 6))
plt.plot(df['Close'].iloc[0:150], label='Cena zamknięcia', color='blue', alpha=0.7)  # Ograniczamy zakres do pierwszych 200 punktów
plt.scatter(kupno[0], kupno[1], marker='^', color='green', s=150, label='Kupno')
plt.scatter(sprzedaz[0], sprzedaz[1], marker='v', color='red', s=150, label='Sprzedaż')
plt.xlabel('Indeks czasowy ')
plt.ylabel('Cena ($)')
plt.title('Wykres transakcji: Kupno i Sprzedaż (Druga Transakcja)')
plt.legend()
plt.grid()
plt.xlim(0, 150)

# **2. Wykres MACD
przeciecia_start = max(0, kupno[0] - 5)
przeciecia_koniec = sprzedaz[0] + 5

plt.figure(figsize=(12, 6))
plt.plot(df['MACD'][przeciecia_start:przeciecia_koniec], label='MACD', color='green')
plt.plot(df['Signal'][przeciecia_start:przeciecia_koniec], label='Sygnał', color='red')
plt.xlabel('Indeks czasowy')
plt.ylabel('Wartość MACD')
plt.title('Przecięcia MACD z sygnałem (Druga Transakcja)')
plt.legend()
plt.grid()
plt.show()


zysk = sprzedaz[1] - kupno[1]
print(f"Transakcja 2 - Kupno: {kupno[1]:.2f} | Sprzedaż: {sprzedaz[1]:.2f}")
print(f"Zysk/Strata: {zysk:.2f}")