# Riskfolio

Mobile portfolio and risk tracker – MTM4186 Mobile Programming, Yıldız Technical University (Team 26)

Riskfolio keeps your investments in one place and tells you whether your portfolio is riskier than you are comfortable with. You take a short risk test, add what you own, and the app compares the two.

- GitHub: https://github.com/bilalipus/Mobile-Programming-Portfolio-App

## Features

- **Sign in** with e-mail or Google (Firebase). You can also continue as a guest; your data then stays on the phone.
- **Risk test**: 10 questions. The first five are about your situation (age, income, savings, time horizon), the last five about how much loss you can accept. Your level from 1 to 7 is the lower of the two scores.
- **Assets**: BIST stocks, US stocks, crypto, gold, silver, foreign currencies and time deposits. Typing 3 letters of a symbol shows suggestions.
- **Adding an asset**: open the Add Asset tab, pick the type, then enter the symbol, quantity and purchase price (for a deposit: amount, yearly interest rate and start date).
- **Deleting an asset**: swipe its card to the left on Home and confirm.
- **Prices** come from Yahoo Finance. If it can't be reached, the app shows sample prices and says so.
- **Home** shows the total value in the middle of an allocation chart, and the return for 1 day, 1 week or since purchase. US stock gains are shown in dollars.
- **Portfolio risk** is the historical volatility of your holdings over the last year (daily prices, weighted by value, annualized). It is converted to the same 1–7 scale and compared with your test result.
- **Suggestions** such as "crypto is a large part of your portfolio" or "everything is in one asset type", depending on your risk level.
- **Greeting** on Home changes with the time of day (good morning / afternoon / evening) and uses your name.
- **Profile**: name and age, retake the test, Turkish / English, sign out.

## Design

| | |
|---|---|
| Background | Dark navy `#0F172A` |
| Accent | Gold `#F59E0B` |
| Profit / loss | Green `#10B981` / red `#EF4444` |
| Font | Inter |

Card layout with a bottom navigation bar (Home, Add Asset, Profile).

## Architecture

MVVM with Provider.

- Models: `Asset`, `UserProfile`, `RiskQuestion`, `PortfolioRisk`, `UserSettings`
- Views: login, risk test, dashboard, add asset, risk comparison, profile, settings
- View models: `AuthViewModel`, `RiskViewModel`, `AssetViewModel`, `SettingsViewModel`
- Services: Yahoo Finance prices (with a sample-price fallback), symbol search, Firebase Auth, local storage with `shared_preferences`

Built with Flutter 3.47.8 (Dart 3.13.7).

## Price data (API)

Prices come from Yahoo Finance's public JSON endpoints over HTTPS. They need no API key, but they are not an official, documented API, so requests can be limited.

| Endpoint | Used for |
|---|---|
| `GET https://query1.finance.yahoo.com/v8/finance/chart/{symbol}?range=1d&interval=1d` | Latest price (`meta.regularMarketPrice`) |
| `GET https://query1.finance.yahoo.com/v8/finance/chart/{symbol}?range=1y&interval=1d` | One year of daily closing prices |
| `GET https://query1.finance.yahoo.com/v1/finance/search?q={text}` | Symbol suggestions |

| Asset | Yahoo symbol | Example |
|---|---|---|
| BIST stock | `{ticker}.IS` | `THYAO.IS` |
| US stock | `{ticker}` | `AAPL` |
| Crypto | `{coin}-USD` | `BTC-USD` |
| Currency | `{currency}TRY=X` | `USDTRY=X` |
| Gold / silver | `GC=F` / `SI=F` | US dollars per ounce |

Gold and silver are converted to liras per gram: ounce price × USD/TRY ÷ 31.1035. Time deposits need no API; they grow with simple interest: amount × (1 + rate × days ÷ 365).

Latest prices are cached for 1 minute and price history for 1 hour. If a request fails, the app uses sample prices and shows a note.

## Risk calculation

The app uses **historical volatility**, calculated from past prices. This is not implied volatility (IV), which is derived from option prices.

1. Daily return of each asset, from closing prices in TRY:

$$r_t = \frac{P_t}{P_{t-1}} - 1$$

2. Covariance between every pair of assets, over the $n$ daily returns they share:

$$\Sigma_{ij} = \frac{1}{n-1} \sum_{t=1}^{n} (r_{i,t} - \bar{r}_i)(r_{j,t} - \bar{r}_j)$$

3. Yearly portfolio volatility, where $w$ is each asset's share of the total value and 252 is the number of trading days in a year:

$$\sigma = \sqrt{w^T \Sigma w} \cdot \sqrt{252}$$

4. The result is placed on the 1–7 scale:

| Level | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|
| Yearly volatility | < 0.5% | 0.5–2% | 2–5% | 5–10% | 10–15% | 15–25% | ≥ 25% |

If the portfolio is 2 or more levels above your test result, the app says it is riskier than your profile; 2 or more below, safer. At least 30 common trading days are needed. Time deposits count as having no price swings.

The code is in `app/lib/services/yahoo_price_service.dart` and `app/lib/viewmodels/risk_math.dart`.

## Running

```bash
cd app
flutter pub get
flutter run
```

Tests:

```bash
flutter test
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/app_flow_test.dart --dart-define=SKIP_SIGN_IN=true
```

## Deliverables

| | |
|---|---|
| Project video | [riskfolio_video.mp4](riskfolio_video.mp4) |
| Design justification | `Design Justification_ Portfolio & Risk Tracker App.pdf` |
| User flow | `Mobil Programming Flow.pdf` |
| Architecture & protocols | `Architecture and Protocols.pdf` |
| Wireframes | [Figma](https://www.figma.com/design/7Uqqtfn9hqFV2WOB6BQZfA/Riskfolio?node-id=3-613) |
| Mockups | [Figma](https://www.figma.com/design/7Uqqtfn9hqFV2WOB6BQZfA/Riskfolio?node-id=0-1) |
| Prototype | [Figma](https://www.figma.com/design/7Uqqtfn9hqFV2WOB6BQZfA/Riskfolio?node-id=3-2) · [Play](https://www.figma.com/proto/7Uqqtfn9hqFV2WOB6BQZfA/Riskfolio?node-id=3-3&starting-point-node-id=3%3A3) |
| First design draft | [Figma](https://www.figma.com/design/X0nQiwhuBcKXb1ha8SyQ9T/Portfolio-and-Risk-Management-App?node-id=0-1&t=FJPlks42g8Hpw5jh-1) |

## Team

| Name | Student No |
|---|---|
| Bilal Aytepe | 23058002 |
| Tayfur Durlanık | 22058020 |

Claude were used as assistants.
