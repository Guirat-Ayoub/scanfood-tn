# ScanFood TN

**A Smart Food Management and Shopping Assistant**

ScanFood TN is a mobile application designed to help consumers make informed food-related decisions. It combines product information, nutritional analysis, price comparison, food inventory management, expense tracking, and AI-powered assistance within a single platform.

The project aims to improve food awareness, simplify shopping decisions, and support better management of household food consumption.

## Table of Contents

- [Project Overview](#project-overview)
- [Features](#features)
- [Technology Stack](#technology-stack)
- [System Architecture](#system-architecture)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Environment Configuration](#environment-configuration)
- [Running the Application](#running-the-application)
- [Project Context](#project-context)
- [Author](#author)

## Project Overview

ScanFood TN consists of three main components:

- **Mobile Application:** Provides the user interface and core application features.
- **Backend API:** Handles business logic, authentication, data processing, and communication between components.
- **Database:** Stores application data, including users, products, shops, and user activity.

An AI-powered assistant is also integrated to provide conversational food-related assistance.

## Features

### Product Information and Analysis
- Barcode scanning and product identification.
- Detailed nutritional information.
- Ingredient and allergen information.
- Nutritional scoring.

### Shopping Assistance
- Product price comparison across shops.
- Smart shopping basket management.
- Product favorites.
- Scan history.

### Food Management
- Food inventory management.
- Recipe suggestions.
- Expense tracking.
- Budget management.

### AI-Powered Assistance
- Conversational food-related assistance.
- Integration with Google Gemini API.
- Support for food recommendations and practical suggestions.

## Technology Stack

| Layer | Technologies |
|---|---|
| Mobile | Flutter, Dart |
| Backend | Python, FastAPI |
| Database | PostgreSQL |
| ORM | SQLAlchemy |
| Database Migrations | Alembic |
| Authentication | JWT |
| AI Integration | Google Gemini API |
| Communication | REST API |

## System Architecture

```text
+---------------------------+
|    Flutter Mobile App     |
|                           |
|  User Interface & Logic   |
+-------------+-------------+
              |
              | REST API
              |
+-------------v-------------+
|       FastAPI Backend     |
|                           |
| Authentication            |
| Business Logic            |
| Data Processing           |
| AI Integration            |
+----------+----------------+
           |
     +-----+------+
     |            |
+----v------+ +---v-----------+
| PostgreSQL| | Google Gemini |
| Database  | | API           |
+-----------+ +---------------+
```

## Project Structure

```text
scanfood-tn/
|
|-- backend/
|   |-- app/
|   |-- ...
|
|-- mobile/
|   |-- lib/
|   |-- android/
|   |-- ...
|
|-- database/
|
|-- docs/
|
|-- .gitignore
|-- README.md
```

## Getting Started

### Prerequisites

Ensure that the following tools are installed:

- Python 3.12 or later
- Flutter SDK
- Dart SDK
- PostgreSQL
- Git

### 1. Clone the Repository

```bash
git clone https://github.com/Guirat-Ayoub/scanfood-tn.git
cd scanfood-tn
```

### 2. Backend Setup

Navigate to the backend directory:

```bash
cd backend
```

Create a Python virtual environment:

```bash
python -m venv .venv
```

Activate it on Windows:

```powershell
.venv\Scripts\Activate.ps1
```

Install dependencies:

```bash
pip install -r requirements.txt
```

### 3. Database Configuration

Create a PostgreSQL database and configure the database connection in the backend environment variables.

Apply database migrations if the project uses Alembic:

```bash
alembic upgrade head
```

### 4. Environment Configuration

Create a `.env` file in the backend directory and configure the required environment variables.

Refer to the environment configuration section below.

### 5. Start the Backend

From the backend directory, run:

```bash
uvicorn app.main:app --reload
```

The API will be available at:

`http://127.0.0.1:8000`

Interactive API documentation:

`http://127.0.0.1:8000/docs`

### 6. Mobile Application Setup

Open a new terminal and navigate to the mobile directory:

```bash
cd mobile
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

Ensure that the API base URL is configured correctly for the target device or emulator.

## Environment Configuration

The backend requires environment variables for database access, authentication, and AI integration.

Example configuration:

```env
DATABASE_URL=your_database_url
JWT_SECRET_KEY=your_secret_key
JWT_ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30
GEMINI_API_KEY=your_gemini_api_key
GEMINI_MODEL=your_gemini_model
```

**Security note:** Never commit real credentials, API keys, or `.env` files to version control.

## Project Context

ScanFood TN is an academic software engineering project developed at SUP'COM.

It brings together mobile application development, backend engineering, relational database management, API integration, and generative AI.

The project provides practical experience in designing and developing a complete client-server application.
