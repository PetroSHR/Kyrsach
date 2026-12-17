# Kyrsach

## Movie & TV Catalog (SwiftUI)

SwiftUI-каталог фільмів і серіалів із даними TMDB.

## Реалізовано

- Перемикач «Фільми / Серіали» з окремими популярними та трендовими списками.
- Екрани деталей фільмів і серіалів із постерами, описом і рейтингами.
- Для фільмів показуються жанри та тривалість; для серіалів — дата першого показу, жанри, тривалість епізоду, сезони й епізоди.
- Спільний локальний список «Дивитись пізніше» з типом елемента; збережені фільми сумісні з попередньою версією.
- Системне меню поширення текстового файлу з назвою, типом, роком, рейтингом, жанрами й описом фільму або серіалу.
- Перемикач світлої та темної теми зі збереженням вибору між запусками.
- Стани завантаження, помилки, повторного запиту й коректна обробка скасування.
- Окремі файли для App, Models, Networking, ViewModels, Views, Persistence та Sharing.

## Структура

- MovieCatalog/App — точка входу та конфігурація.
- MovieCatalog/Models — моделі фільмів, серіалів, деталей і відповіді зі списком.
- MovieCatalog/Networking — клієнт API, маршрути, помилки та URL постерів.
- MovieCatalog/ViewModels — окреме завантаження фільмів, серіалів і деталей.
- MovieCatalog/Views — головний екран, картки та екрани деталей.
- MovieCatalog/Persistence — локальне збереження списку.
- MovieCatalog/Sharing — інтеграція з iOS Activity View.
- Configuration — локальна конфігурація секретів.

## Відкриття та запуск на Mac

1. Відкрий `Kyrsach.xcodeproj` у Xcode. Для повторної генерації проєкту встанови [XcodeGen](https://github.com/yonaskolb/XcodeGen) і запусти `xcodegen generate`.
2. Скопіюй `Configuration/Secrets.xcconfig.example` у `Configuration/Secrets.xcconfig` і встав свій TMDB API key у `TMDB_API_KEY`.
3. `project.yml` під’єднує `Secrets.xcconfig` для Debug і Release. Значення `TMDB_API_KEY` передається в `Info.plist` як `TMDBAPIKey`.
4. Вибери iOS Simulator і запусти scheme `MovieCatalog`.
5. Перевір перемикач фільмів/серіалів і теми, завантаження даних, деталі, збереження, видалення та експорт текстового файлу для обох типів.

Не додавай Configuration/Secrets.xcconfig до Git: файл уже виключений через .gitignore.

## API

Офіційна документація: https://developer.themoviedb.org/docs

Використовуються:
- GET /3/movie/popular
- GET /3/trending/movie/week
- GET /3/movie/{movie_id}
- GET /3/tv/popular
- GET /3/trending/tv/week
- GET /3/tv/{series_id}

Зображення будуються за схемою TMDB з базовим URL image.tmdb.org/t/p і розміром w500 або w780.

На головному екрані показується читабельна атрибуція: “This product uses the TMDB API but is not endorsed or certified by TMDB.”
