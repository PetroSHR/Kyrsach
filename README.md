# Kyrsach

## Movie Catalog (SwiftUI)


SwiftUI-каркас каталогу фільмів за індивідуальним завданням №10.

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
- MovieCatalogTests — зарезервовано для тестів, поки без тестових файлів.

## Підключення TMDB у Xcode

1. Створи TMDB API Read Access Token у налаштуваннях свого акаунта TMDB.
2. Скопіюй Configuration/Secrets.xcconfig.example у Configuration/Secrets.xcconfig і встав токен у TMDB_ACCESS_TOKEN.
3. У Xcode додай Secrets.xcconfig як Base Configuration для Debug і Release.
4. Додай у налаштування Info значення TMDBAccessToken з Build Setting TMDB_ACCESS_TOKEN.
5. Додай файли з MovieCatalog і створи iOS App target з SwiftUI.

Токен не коміть у Git. Файл Secrets.xcconfig виключений через .gitignore.

## Платформа

Потрібен deployment target iOS 17 або новіший.

## API

Офіційна документація: https://developer.themoviedb.org/docs

Використовуються:
- GET /3/movie/popular
- GET /3/trending/movie/week
- GET /3/movie/{movie_id}

Зображення будуються за схемою TMDB з базовим URL image.tmdb.org/t/p і розміром w500 або w780.

