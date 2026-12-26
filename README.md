# RouteTracer — информационная система транспортной компании

![Java](https://img.shields.io/badge/Java-21-orange?style=flat-square)
![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3.4-brightgreen?style=flat-square)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-14+-blue?style=flat-square)
![Spring Security](https://img.shields.io/badge/Spring%20Security-6.x-green?style=flat-square)

## Описание проекта

**Дипломная работа студента группы ПИ22-2 Финансового университета при Правительстве РФ**

Веб-приложение на Java и Spring для автоматизации работы транспортной компании: маршруты, заказы, транспорт и **GPS-трекинг** выполнения доставки. Доступ разграничен по ролям: **заказчик**, **перевозчик**, **администратор**.

**Цель** — упростить планирование маршрутов, назначение транспорта, контроль статусов заказов и **наблюдение за фактическим перемещением** по телеметрии.

---

## Функциональные возможности

### Заказчик (клиент)

- Создание и управление маршрутами / заказами в рамках приложения
- Просмотр статусов своих перевозок

### Перевозчик

- Управление своим автопарком (транспорт, документы и изображения)
- Просмотр доступных маршрутов, принятие заказа в работу
- **Страница карты `/map`** — запись координат с браузера (геолокация) или симулятор; сессии трекинга привязаны к маршруту (`routeId`)
- **Продолжить запись** — возобновление отправки точек в уже активную сессию после закрытия страницы (без создания новой сессии)

### Администратор

- Полномочия по данным и пользователям в соответствии с реализованной логикой приложения

### Общее

- Регистрация, вход, Spring Security (BCrypt, CSRF для форм; REST `/api/**` с отключённым CSRF по конфигурации)
- REST **телеметрии** и **сессий трекинга**
- **Прогресс по маршруту**: API `GET /api/routes/{routeId}/progress` и отображение на странице деталей маршрута (план vs факт по точкам сессии)
- Freemarker-шаблоны, Flyway-миграции схемы БД

---

## Технологический стек

| Компонент | Технология |
|-----------|------------|
| Язык | Java 21 |
| Фреймворк | Spring Boot 3.4.x |
| Веб | Spring MVC |
| Данные | Spring Data JPA, Hibernate |
| Безопасность | Spring Security |
| БД | PostgreSQL 14+ |
| Миграции | Flyway |
| Шаблоны | FreeMarker |
| Сборка | Maven |
| Клиент карты (трекер) | Яндекс.Карты API 2.1 (страница `/map`) |

---

## Структура проекта (корень репозитория — обычно `RouteTracer`)

```
RouteTracer/
├── src/
│   ├── main/
│   │   ├── java/com/example/coursework_tc/
│   │   │   ├── config/           # Security и прочая конфигурация
│   │   │   ├── controller/       # MVC-страницы и REST (телеметрия, сессии, прогресс маршрута)
│   │   │   ├── dto/
│   │   │   │   ├── api/          # Ответы об ошибках API
│   │   │   │   ├── session/      # DTO сессий трекинга
│   │   │   │   ├── route/        # DTO прогресса маршрута
│   │   │   │   └── telemetry/    # DTO точек телеметрии
│   │   │   ├── exception/
│   │   │   ├── model/            # JPA-сущности и enums (роли, статусы маршрута и т.д.)
│   │   │   ├── repository/
│   │   │   ├── service/ и service/impl/
│   │   │   └── RouteTracerApplication.java
│   │   └── resources/
│   │       ├── application.yaml
│   │       ├── css/
│   │       ├── db/migration/     # Flyway (версии схемы БД)
│   │       ├── static/
│   │       └── templates/        # Freemarker (.ftlh)
│   └── test/
├── .mvn/
├── pom.xml                       # artifactId: RouteTracer
├── mvnw, mvnw.cmd
└── README.md
```

---

## Запуск локально

### Требования

- JDK 21+
- Maven 3.8+ (или только `./mvnw`)
- PostgreSQL 14+
- Git

### База данных

Создай БД (имя по умолчанию совпадает с дефолтом в `application.yaml`):

```sql
CREATE DATABASE transport_company_db;
```

### Переменные окружения

Подключение задаётся в `src/main/resources/application.yaml`. По умолчанию используются `localhost`, пользователь `postgres` и пустой пароль. Для конкретной среды значения перекрываются переменными окружения Spring Boot:

```bash
export SPRING_DATASOURCE_URL="jdbc:postgresql://localhost:5432/transport_company_db"
export SPRING_DATASOURCE_USERNAME="postgres"
export SPRING_DATASOURCE_PASSWORD="your_password"
```

### Сборка и запуск

```bash
./mvnw clean package
java -jar target/RouteTracer-0.0.1-SNAPSHOT.jar
```

Или без сборки JAR:

```bash
./mvnw spring-boot:run
```

Приложение: **http://localhost:8080** (порт задан в `application.yaml`).

### Схема БД

- Стартуют **миграции Flyway** (`spring.flyway.baseline-on-migrate: true`).
- Дополнительно включён **`spring.jpa.hibernate.ddl-auto: update`** (по умолчанию), поэтому Hibernate может подстраивать схему под модели. Для продакшена обычно используют только миграции и отключают авто-обновление схемы.

### Трекинг на карте

- Открытие с привязкой к маршруту: **`/map?vehicleId=<id>&routeId=<id>`** (например, с кнопки «Открыть трекинг» на странице маршрута).
- Новая сессия создаётся только с **`routeId`** в запросе старта (как в UI при наличии маршрута в URL).
- Если сессия уже **активна**, повторный старт того же транспорта вернёт ошибку; используй **«Продолжить запись»** или завершение сессии через **`POST /api/sessions/{id}/stop`**.

### Тесты

Интеграционный тест контекста Spring поднимает приложение с Flyway и реальной конфигурацией БД — нужна доступная PostgreSQL с указанной БД (иначе тесты контекста могут падать). Юнит-тесты сервисов с моками выполняются без БД.

---

## Запуск в Docker

Нужны Docker и Docker Compose. Приложению нужна PostgreSQL, поэтому Compose поднимает и базу, и само приложение.

### Из репозитория

Это основной способ для тех, кто клонировал проект:

```bash
git clone https://github.com/Arsenoid/RouteTracer.git
cd RouteTracer
docker compose up --build
```

Compose соберёт образ из `Dockerfile` и запустит контейнеры. Приложение: **http://localhost:8080**

Остановка:

```bash
docker compose down
```

### Опубликованный образ

Образ также лежит в GitHub Container Registry:

```text
ghcr.io/arsenoid/routetracer:0.0.1-dcb485a
```

Тот же образ доступен по тегу `sha-dcb485a`.

Скачать его можно так:

```bash
docker pull ghcr.io/arsenoid/routetracer:0.0.1-dcb485a
```

Чтобы запустить именно этот образ, а не локальную сборку, в `docker-compose.yml` у сервиса `app` нужно убрать `build: .` и указать:

```yaml
image: ghcr.io/arsenoid/routetracer:0.0.1-dcb485a
```

После этого:

```bash
docker compose up
```

Для обычного запуска из репозитория этот шаг не нужен.

---

## Лицензия и авторство

Pet-проект: личная разработка для практики и экспериментов; использование и распространение — по согласованию с автором.
