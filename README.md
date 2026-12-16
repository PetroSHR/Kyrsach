# Kyrsach

## Movie Catalog (SwiftUI)

SwiftUI-каталог фільмів за індивідуальним завданням №10.

## Реалізовано

- Головний екран із популярними та трендовими фільмами TMDB.
- Екран деталей з описом, рейтингом, жанрами, тривалістю та постером.
- Локальний список «Дивитись пізніше» через UserDefaults.
- Системне меню поширення назви фільму через Activity View.
- Стани завантаження, помилки та повторного запиту.
- Окремі файли для App, Models, Networking, ViewModels, Views, Persistence та Sharing.

## Структура

- MovieCatalog/App — точка входу та конфігурація.
- MovieCatalog/Models — моделі фільму, деталей і відповіді зі списком.
- MovieCatalog/Networking — клієнт API, маршрути, помилки та URL постерів.
- MovieCatalog/ViewModels — завантаження даних і стан екранів.
- MovieCatalog/Views — головний екран, картки та деталі.
- MovieCatalog/Persistence — локальне збереження списку.
- MovieCatalog/Sharing — інтеграція з iOS Activity View.
- Configuration — локальна конфігурація секретів.

## Інтеграція на Mac

1. Відкрий клон репозиторію в Xcode. Якщо він уже є на Mac, спершу виконай git pull origin main.
2. Створи в корені репозиторію новий target типу iOS App з інтерфейсом SwiftUI та назвою MovieCatalog.
3. Додай наявні Swift-файли з папки MovieCatalog до нового target. Якщо Xcode згенерував шаблонні App або ContentView файли, прибери їх із target або заміни так, щоб у застосунку була лише одна точка входу @main — MovieCatalogApp.swift.
4. Встанови deployment target iOS 17 або новіший.
5. Скопіюй Configuration/Secrets.xcconfig.example у Configuration/Secrets.xcconfig і встав свій TMDB API Read Access Token у TMDB_ACCESS_TOKEN.
6. Під’єднай Secrets.xcconfig як Base Configuration для Debug і Release. У налаштуваннях Info додай ключ TMDBAccessToken зі значенням $(TMDB_ACCESS_TOKEN).
7. Збери застосунок і запусти його в iOS Simulator. Перевір списки, постери, деталі, «Дивитись пізніше» та поширення.
8. Закоміть і запуш зміни Xcode-проєкту та виправлення в main.

Не додавай Configuration/Secrets.xcconfig до Git: файл уже виключений через .gitignore.

## API

Офіційна документація: https://developer.themoviedb.org/docs

Використовуються:
- GET /3/movie/popular
- GET /3/trending/movie/week
- GET /3/movie/{movie_id}

Зображення будуються за схемою TMDB з базовим URL image.tmdb.org/t/p і розміром w500 або w780.

Застосунок має містити помітне зазначення: “This product uses the TMDB API but is not endorsed or certified by TMDB.”