# Smart Expense & Shared Flat Budget Tracker (SplitWise Pro)

A modern full-stack finance management tool designed for flatmates, roommates, and project teams to log group expenses, split bills (equal, percentage, or exact amounts), calculate real-time net balances, and minimize cross-debts automatically using the **Min Cash Flow Algorithm**.

Built for **Web Technology (WT) Course Project**.

---

## 🌟 Key Features

### 1. React Frontend (Visual Dashboard)
- **Visual Analytics**: Interactive Category Expense Breakdown (Doughnut Chart) and Member Spending vs. Fair Share (Bar Chart) powered by **Chart.js** and `react-chartjs-2`.
- **Payment & Settlement Transaction History**:
  - Dedicated ledger tracking every money transfer between flatmates.
  - Displays transfer flow (Payer $\rightarrow$ Receiver), Amount, Payment Channel (📱 UPI, 💵 Cash, 🏦 Net Banking), Date/Time, Notes, and unique Transaction Reference (`TXN-...`).
  - Search & filter payments by member name or reference code.
  - 1-click **Record Payment** to log custom direct payments anytime.
- **Flexible Bill Splitting**:
  - **Equal Split**: Even division across all selected members.
  - **Percentage Split**: Custom percentage weights with real-time total percentage validation ($\sum \% = 100\%$).
  - **Exact Amounts**: Itemized bill matching with remaining balance indicator ($\sum \text{exact} = \text{total}$).
- **Interactive Balance Summary Cards**: Real-time cards displaying Total Group Expenses, Personal Net Balance ("You are owed" / "You owe"), Total Paid, and Fair Share.
- **Dynamic Currency Formatting**: Instant toggle between INR (₹), USD ($), EUR (€), and GBP (£).
- **Group Management**: Seamless switching between different groups (Flatmates, Vacation Trips, Project Teams) with group creation support.
- **Automated Settlement Reports**: One-click generation of comprehensive settlement statements with copy-to-clipboard (WhatsApp/Slack format) and print capability.

### 2. Java REST Backend
- **Lightweight High-Performance REST Server**: Built using Java SE (`jdk.httpserver`), completely zero-dependency (no external Maven jar hell required to compile or run).
- **Min Cash Flow Debt-Simplification Algorithm**:
  - Converts complex $N \times (N-1)/2$ mutual debts into at most $N-1$ direct transactions.
  - Eliminates circular and intermediate debts.
- **Thread-Safe Atomic Transactions**:
  - `ReentrantReadWriteLock` ensuring concurrency safety.
  - ACID-like consistency for multi-user balance updates.
  - Persistent JSON storage with atomic file rename operations (`tracker_data.json`).
- **RESTful Endpoints**: Full CRUD support for Users, Groups, Expenses, Settlements, Balances, and Debt Minimization.

---

## 📐 System Architecture

```mermaid
flowchart TD
    subgraph Client["React Frontend (Port 3000)"]
        UI["Visual Dashboard"]
        Charts["Chart.js (Doughnut & Bar)"]
        Forms["Bill Splitting (Equal / % / Exact)"]
        SettleModal["UPI Settlement & Settle-Up Modal"]
        ReportModal["Automated Settlement Reports"]
    end

    subgraph Server["Java REST Backend (Port 8085)"]
        Router["HttpServer Router & CORS Handler"]
        ApiEndpoints["REST Endpoints (/api/*)"]
        Simplifier["DebtSimplifier (Min Cash Flow Engine)"]
        ReportGen["ReportGenerator"]
        Store["DataStore (Thread-safe Concurrent Storage)"]
        DB[(Persistent JSON Store)]
    end

    UI -->|HTTP / JSON| Router
    Forms -->|POST /api/expenses| Router
    SettleModal -->|POST /api/settlements| Router
    Router --> ApiEndpoints
    ApiEndpoints --> Simplifier
    ApiEndpoints --> ReportGen
    ApiEndpoints --> Store
    Store --> DB
```

---

## 💡 The Min Cash Flow Algorithm Explained

In shared flats, mutual pairwise debts quickly become confusing:
- Aarav owes Rhea ₹500
- Rhea owes Kabir ₹500
- Kabir owes Ananya ₹1,000

Instead of 3 separate transactions involving middleman transfers, the **Min Cash Flow Algorithm** computes the **Net Amount** for every member:

$$\text{Net Balance}_i = \text{Total Paid}_i - \text{Total Owed}_i$$

1. $\sum \text{Net Balance}_i = 0$ in any closed group.
2. We identify the person with maximum debt ($\max \text{Debtor}$) and the person with maximum credit ($\max \text{Creditor}$).
3. Settle $\min(-\text{debt}, \text{credit})$ directly between them.
4. Update balances and repeat until all balances are within $\epsilon = 0.01$.

**Result:** An arbitrary web of debts across $N$ flatmates is reduced to at most $N-1$ simple payments!

---

## 🚀 Getting Started

### Prerequisites
- **Java JDK 17+** (JDK 21 or 27 recommended)
- **Node.js 18+** & npm

### Quick One-Click Run (Windows)

Simply double click `start-all.bat` or run in PowerShell:
```powershell
.\start-all.ps1
```
This script will:
1. Compile the Java source files into `backend/bin`.
2. Start the Java REST API server on `http://localhost:8085`.
3. Launch the React Vite frontend on `http://localhost:3000`.

---

### Manual Step-by-Step Run

#### Step 1: Start Java Backend
```powershell
cd backend
javac -encoding UTF-8 -d bin src/com/tracker/model/*.java src/com/tracker/util/*.java src/com/tracker/service/*.java src/com/tracker/repository/*.java src/com/tracker/api/*.java
java -cp bin com.tracker.api.ApiServer 8085
```

#### Step 2: Start React Frontend
```powershell
cd frontend
npm install
npm run dev -- --port 3000
```
Open **[http://localhost:3000](http://localhost:3000)** in your browser.

---

## 📡 REST API Reference

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/health` | Healthcheck endpoint |
| `GET` | `/api/users` | List all users |
| `POST` | `/api/users` | Create a new user |
| `GET` | `/api/groups` | List all expense groups |
| `POST` | `/api/groups` | Create a new flat/trip group |
| `GET` | `/api/groups/{id}/balances` | Get net balance breakdown for all members |
| `GET` | `/api/groups/{id}/debts` | Run Min Cash Flow algorithm and return simplified payments |
| `GET` | `/api/groups/{id}/report` | Generate full automated settlement report |
| `GET` | `/api/expenses?groupId={id}` | Get list of expenses for a group |
| `POST` | `/api/expenses` | Add a new expense with Equal / Percentage / Exact split |
| `DELETE` | `/api/expenses/{id}` | Delete an expense and recalculate balances |
| `GET` | `/api/settlements?groupId={id}` | Get list of historical money transfer transactions for a group |
| `POST` | `/api/settlements` | Record a debt settlement payment with payment channel and TXN ref |
| `DELETE` | `/api/settlements/{id}` | Void or delete a settlement payment transaction |
| `POST` | `/api/seed` | Reset datastore to realistic sample flatmate data |

---

## 📁 Project Structure

```
WT_COUSRE_PROJECT/
├── backend/
│   ├── src/com/tracker/
│   │   ├── api/          # ApiServer & REST handlers
│   │   ├── model/        # User, Group, Expense, Settlement, DebtTransaction
│   │   ├── repository/   # Thread-safe DataStore with JSON file persistence
│   │   ├── service/      # DebtSimplifier (Min Cash Flow) & ReportGenerator
│   │   ├── util/         # Zero-dependency JsonUtil serializer/parser
│   │   └── test/         # DebtSimplifierTest unit test
│   ├── run-backend.bat   # Backend startup script (cmd)
│   └── run-backend.ps1   # Backend startup script (PowerShell)
├── frontend/
│   ├── src/
│   │   ├── api/          # Fetch API client
│   │   ├── components/   # Navbar, BalanceCards, DebtSimplificationCard, ExpenseCharts, Modals
│   │   ├── utils/        # Currency & Date formatters
│   │   ├── App.jsx       # Root dashboard state & orchestration
│   │   ├── index.css     # Dark mode glassmorphic styling
│   │   └── main.jsx
│   ├── package.json
│   └── vite.config.js    # Vite configuration with API proxy to port 8085
├── start-all.bat         # One-click fullstack runner for Windows
├── start-all.ps1         # One-click PowerShell launcher
└── README.md             # Project documentation
```
