# Руководство по разработке FoodScan 🛠️

## Настройка окружения

### Требования
- **Xcode 14.0+**
- **iOS 15.0+**
- **Swift 5.7+**
- **macOS 12.0+**

### Установка
1. Клонируйте репозиторий
2. Откройте `FoodScan.xcodeproj` в Xcode
3. Выберите симулятор или подключенное устройство
4. Нажмите ⌘+R для запуска

## Структура проекта

### Организация файлов
```
FoodScan/
├── Views/                    # Основные экраны
├── Components/              # Переиспользуемые компоненты
├── Services/                # Бизнес-логика
├── Managers/                # Менеджеры и контроллеры
├── Models/                  # Модели данных
├── Utils/                   # Утилиты и хелперы
└── ProductCacheModel.xcdatamodeld/ # Core Data модель
```

### Соглашения по именованию

#### Файлы
- **Views**: `MainView.swift`, `ProductDetailView.swift`
- **Components**: `ProductRowView.swift`, `ScanningComponents.swift`
- **Services**: `ProductService.swift`
- **Managers**: `CoreDataManager.swift`, `CameraManager.swift`
- **Models**: `ProductModel.swift`
- **Utils**: `Utils.swift`

#### Классы и структуры
- **Views**: `MainView`, `BarcodeScannerView`
- **Components**: `ProductRowView`, `ScanningArea`
- **Services**: `ProductService`
- **Managers**: `CoreDataManager`, `CameraManager`
- **Models**: `Product`, `Ingredient`

#### Переменные и функции
- **camelCase**: `productName`, `nutriscoreGrade`
- **Приватные**: `private var customName`
- **Публичные**: `func loadCachedProducts()`

## Архитектурные принципы

### MVVM + Services
- **Views** - SwiftUI представления
- **ViewModels** - логика представления (встроена в Views)
- **Services** - бизнес-логика
- **Managers** - управление ресурсами
- **Models** - структуры данных

### Принципы SOLID
1. **Single Responsibility** - каждый класс имеет одну ответственность
2. **Open/Closed** - открыт для расширения, закрыт для модификации
3. **Liskov Substitution** - подклассы должны заменять базовые классы
4. **Interface Segregation** - интерфейсы должны быть специфичными
5. **Dependency Inversion** - зависимость от абстракций, не от конкретики

## Работа с данными

### Core Data
```swift
// Создание нового продукта
let product = ProductCache(context: context, barcode: "123", product: productData)

// Сохранение
try context.save()

// Загрузка
let request: NSFetchRequest<ProductCache> = ProductCache.fetchRequest()
let products = try context.fetch(request)
```

### API запросы
```swift
// Асинхронный запрос
func fetchProductAsync(barcode: String) async throws -> Product? {
    let url = URL(string: "https://world.openfoodfacts.org/api/v0/product/\(barcode).json")!
    let (data, _) = try await URLSession.shared.data(from: url)
    let response = try JSONDecoder().decode(ProductResponse.self, from: data)
    return response.product
}
```

## UI/UX принципы

### SwiftUI Best Practices
1. **@State** для локального состояния
2. **@StateObject** для ObservableObject
3. **@Environment** для глобальных значений
4. **@Published** для уведомлений об изменениях

### Компоненты
```swift
// Переиспользуемый компонент
struct CustomButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
        }
    }
}
```

### Анимации
```swift
// Плавные анимации
.animation(.easeInOut(duration: 0.3), value: isVisible)
.scaleEffect(isPressed ? 0.95 : 1.0)
```

## Тестирование

### Unit тесты
```swift
func testNutriScoreHelper() {
    XCTAssertEqual(NutriScoreHelper.color(for: "a"), .nutriscoreA)
    XCTAssertEqual(NutriScoreHelper.description(for: "a"), "Отличное качество")
}
```

### UI тесты
```swift
func testScanningFlow() {
    let app = XCUIApplication()
    app.launch()
    
    app.buttons["Начать сканирование"].tap()
    // Тестирование UI элементов
}
```

## Отладка

### Логирование
```swift
// Используйте print для отладки
print("🔍 Начинаем обработку продукта: \(barcode)")

// Структурированное логирование
print("✅ Продукт сохранен: \(product.displayName)")
print("❌ Ошибка: \(error.localizedDescription)")
```

### Breakpoints
- Установите breakpoints в критических местах
- Используйте условные breakpoints
- Анализируйте состояние переменных

## Производительность

### Оптимизация
1. **LazyVStack** для больших списков
2. **@StateObject** вместо @ObservedObject где возможно
3. **onAppear** для инициализации
4. **DispatchQueue.main.async** для UI обновлений

### Память
```swift
// Слабая ссылка для избежания retain cycles
weak var delegate: CameraDelegate?

// Очистка ресурсов
deinit {
    cameraManager.stopSession()
}
```

## Безопасность

### Обработка ошибок
```swift
do {
    let result = try await fetchProduct(barcode: code)
    // Обработка успешного результата
} catch {
    print("❌ Ошибка: \(error.localizedDescription)")
    // Показ пользователю
}
```

### Валидация данных
```swift
guard let barcode = barcode, !barcode.isEmpty else {
    throw ValidationError.invalidBarcode
}
```

## Развертывание

### Конфигурация
1. Настройте Bundle Identifier
2. Выберите команду разработки
3. Настройте Capabilities (Camera)
4. Добавьте иконки приложения

### App Store
1. Создайте архив (Product → Archive)
2. Загрузите в App Store Connect
3. Заполните метаданные
4. Отправьте на ревью

## Стиль кода

### Форматирование
- Отступы: 4 пробела
- Максимальная длина строки: 120 символов
- Пустые строки между функциями
- Комментарии для сложной логики

### Документация
```swift
/// Загружает продукт по штрих-коду из API
/// - Parameter barcode: Штрих-код продукта
/// - Returns: Объект Product или nil если не найден
/// - Throws: NetworkError при ошибке сети
func fetchProduct(barcode: String) async throws -> Product?
```

## Git workflow

### Ветки
- `main` - основная ветка
- `feature/название` - новая функциональность
- `bugfix/название` - исправление багов
- `hotfix/название` - критические исправления

### Коммиты
```
feat: добавить поддержку QR-кодов
fix: исправить ошибку сканирования
docs: обновить README
refactor: вынести компоненты в отдельные файлы
```

## Полезные ресурсы

### Документация
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [AVFoundation](https://developer.apple.com/documentation/avfoundation)
- [Core Data](https://developer.apple.com/documentation/coredata)

### Инструменты
- **Xcode** - основная IDE
- **Simulator** - тестирование на симуляторе
- **Instruments** - профилирование производительности
- **Git** - контроль версий

---

**Удачной разработки! 🚀**
