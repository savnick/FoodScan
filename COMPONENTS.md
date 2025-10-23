# Компоненты FoodScan 📦

## Views (Экраны)

### MainView
**Файл:** `Views/MainView.swift`
**Описание:** Главный экран приложения с историей сканированных продуктов
**Функции:**
- Отображение списка всех отсканированных продуктов
- Переключение между главным экраном и историей
- Кнопки "Сканировать" и "Очистить"
- Навигация к детальному виду продукта

### BarcodeScannerView
**Файл:** `Views/BarcodeScannerView.swift`
**Описание:** Экран сканирования штрих-кодов и QR-кодов
**Функции:**
- Управление камерой через CameraManager
- Отображение области сканирования
- Обработка результатов сканирования
- Редактирование названий продуктов/QR-кодов
- Интеграция с ProductService для получения данных

### ProductDetailView
**Файл:** `Views/ProductDetailView.swift`
**Описание:** Детальная информация о продукте или QR-коде
**Функции:**
- Отображение полной информации о продукте
- Пищевая ценность (Nutri-Score) с цветовой индикацией
- Список ингредиентов
- Редактирование названия
- Поделиться информацией

## Components (Компоненты)

### ProductRowView
**Файл:** `Components/ProductRowView.swift`
**Описание:** Компонент строки продукта в списке
**Свойства:**
- `product: ProductCache` - данные продукта
- `onTap: () -> Void` - обработчик нажатия
**Функции:**
- Отображение названия, бренда, даты
- Иконка типа (штрих-код/QR-код)
- Форматирование даты

### ScanningComponents
**Файл:** `Components/ScanningComponents.swift`
**Описание:** Набор компонентов для сканирования

#### ScanningArea
- Область сканирования с рамкой
- Поддержка анимированной линии сканирования
- Настройка размеров и позиции

#### ScannerCorner
- Углы рамки сканирования
- Поддержка анимации
- Настраиваемый цвет

#### ScannerLine
- Анимированная линия сканирования
- Градиентный эффект
- Автоматическая анимация

#### InfoRow
- Строка информации с иконкой
- Настраиваемый цвет значения
- Гибкая компоновка

#### CustomButtonStyle
- Кастомный стиль кнопок
- Анимация нажатия
- Настраиваемые цвета

### ShareSheet
**Файл:** `Components/ShareSheet.swift`
**Описание:** Компонент для поделиться информацией
**Функции:**
- Интеграция с UIActivityViewController
- Поддержка всех стандартных способов поделиться
- SwiftUI совместимость

## Services (Сервисы)

### ProductService
**Файл:** `Services/ProductService.swift`
**Описание:** Сервис для работы с продуктами
**Функции:**
- Загрузка данных о продуктах из API
- Кэширование в Core Data
- Обработка ошибок сети
- Работа с OpenFoodFacts API

## Managers (Менеджеры)

### CoreDataManager
**Файл:** `Managers/CoreDataManager.swift`
**Описание:** Менеджер для работы с Core Data
**Функции:**
- Инициализация Core Data стека
- CRUD операции с ProductCache
- Кодирование/декодирование ингредиентов
- Управление кэшем продуктов

### CameraManager
**Файл:** `Managers/CameraManager.swift`
**Описание:** Менеджер для работы с камерой
**Функции:**
- Настройка и управление камерой
- Обработка разрешений
- Сканирование штрих-кодов и QR-кодов
- Управление фонариком
- Настройка области сканирования

## Models (Модели)

### ProductModel
**Файл:** `Models/ProductModel.swift`
**Описание:** Модели данных для продуктов

#### Product
```swift
struct Product: Codable, Identifiable {
    let id: String
    let productName: String?
    let brands: String?
    let ingredients: [Ingredient]?
    let nutriscoreGrade: String?
    let imageUrl: String?
    let categories: String?
    let nutritionGrades: String?
    
    // Computed properties
    var displayName: String
    var brandName: String
    var ingredientsString: String
    var structuredIngredients: [Ingredient]
    var nutritionScore: String
    var nutritionScoreColor: String
}
```

#### Ingredient
```swift
struct Ingredient: Codable, Identifiable {
    let id: String
    let text: String
}
```

## Utils (Утилиты)

### Utils
**Файл:** `Utils/Utils.swift`
**Описание:** Вспомогательные функции и расширения

#### DateFormatter
- `shortDate` - форматирование дат в формате dd.MM.yyyy

#### Date Extension
- `formattedShort()` - удобное форматирование дат

#### Color Extensions
- Предопределенные цвета для Nutri-Score
- `nutriscoreA`, `nutriscoreB`, `nutriscoreC`, `nutriscoreD`, `nutriscoreE`

#### NutriScoreHelper
- `color(for:)` - получение цвета по оценке
- `description(for:)` - описание качества
- `subtitle(for:)` - рекомендации
- `displayGrade(for:)` - отображаемая оценка

## Взаимодействие компонентов

```
MainView
├── ProductRowView (для каждого продукта)
└── BarcodeScannerView (при нажатии "Сканировать")
    ├── ScanningArea
    ├── ScannerCorner
    ├── ScannerLine
    └── CameraManager
        └── ProductService
            └── CoreDataManager

ProductDetailView (при выборе продукта)
├── ShareSheet (при нажатии "Поделиться")
└── CoreDataManager (для обновления названия)
```

## Принципы дизайна

1. **Разделение ответственности** - каждый компонент имеет четко определенную роль
2. **Переиспользование** - компоненты можно использовать в разных местах
3. **Инкапсуляция** - внутренняя логика скрыта от внешнего использования
4. **Тестируемость** - компоненты легко тестировать изолированно
5. **Модульность** - изменения в одном компоненте не влияют на другие
