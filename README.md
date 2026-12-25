# AL Fluent JSON Builder

A fluent interface library for Microsoft Dynamics 365 Business Central that enables easy, chainable creation of JSON objects and arrays in AL. This extension provides a developer-friendly API for building complex JSON structures programmatically, making it easier to compose payloads for APIs and integrations.

## Features

- **Fluent Interface**: Chain methods together for intuitive JSON construction
- **Type Safety**: Automatic conversion of AL data types to JSON
- **Nested Structures**: Support for complex nested objects and arrays
- **Complex Data Type Support**: Add pre-built JsonObjects and JsonArrays without breaking the fluent chain
- **Navigation**: Navigate through JSON structures with selectors and path-based access
- **Editing**: Modify existing JSON structures programmatically
- **Export**: Generate JSON as Text, JsonObject, JsonToken, or download to file
- **Validation**: Built-in error handling and validation

## Installation

There is no published binary on the [Releases page](https://github.com/Brad-Fullwood/AL-Fluent-JSON-Builder/releases) yet. Until one is published, build the main library from source.

### Build the library from source

1. Clone this repository and open the `Fluent JSON Builder/` folder (the project containing [the main app manifest](Fluent%20JSON%20Builder/app.json)) in Visual Studio Code with Microsoft's AL Language extension.
2. Configure a compatible Business Central development sandbox in your local launch configuration. The current source targets Business Central application version 26.0.0.0 (runtime 15.0).
3. Run **AL: Download Symbols**, then **Ctrl+Shift+B** to compile and package the main library. See Microsoft's [AL development setup](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-get-started) and [AL keyboard shortcuts](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-keyboard-shortcuts).
4. Install the resulting main library `.app` in your intended Business Central environment using your normal extension installation process. Do not install the test project as the library.

The [CI workflow](https://github.com/Brad-Fullwood/AL-Fluent-JSON-Builder/actions/workflows/CICD.yaml) also builds the application; workflow artifacts are temporary, may require GitHub sign-in and are not published releases.

### Add the dependency

For a build from the current main source manifest (version 1.2.0.0), add the following dependency to your app's `app.json`. If installing a different build, use the version from the installed library's actual manifest.

```json
{
    "dependencies": [
        {
            "id": "2ba7d01b-9774-402a-9c65-30bab2b16059",
            "name": "Fluent JSON Builder",
            "publisher": "Brad Fullwood",
            "version": "1.2.0.0"
        }
    ]
}
```

## Quick Start

### Basic Usage

```al
var
    FluentBuilder: Codeunit "Fluent JSON Builder";
    JsonResult: JsonObject;
    JsonText: Text;

// Create a simple JSON object
FluentBuilder.New()
    .Add('name', 'John Doe')
    .Add('age', 30)
    .Add('active', true)
    .Finish(JsonResult, false);

// Get as text
FluentBuilder.New()
    .Add('message', 'Hello World')
    .Finish(JsonText, false);
// Result: {"message":"Hello World"}
```

### Nested Objects

```al
var
    FluentBuilder: Codeunit "Fluent JSON Builder";
    JsonResult: JsonObject;

FluentBuilder.New()
    .Add('name', 'John Doe')
    .AddObject('address')
        .Add('street', '123 Main St')
        .Add('city', 'Anytown')
        .AddObject('coordinates')
            .Add('latitude', 40.7128)
            .Add('longitude', -74.0060)
    .Finish(JsonResult, false);
```

### Arrays

```al
var
    FluentBuilder: Codeunit "Fluent JSON Builder";
    JsonResult: JsonObject;

FluentBuilder.New()
    .Add('name', 'Shopping List')
    .AddArray('items')
        .Add('Milk')
        .Add('Bread')
        .Add('Eggs')
    .Finish(JsonResult, false);
```

### Complex Structures

```al
var
    FluentBuilder: Codeunit "Fluent JSON Builder";
    JsonResult: JsonObject;

FluentBuilder.New()
    .Add('company', 'Contoso Ltd')
    .AddObject('employees')
        .AddArray('developers')
            .Add('John Doe')
            .Add('Jane Smith')
    .BackToRoot()
    .AddArray('projects')
        .AddObject('')
            .Add('name', 'Project Alpha')
            .Add('budget', 100000)
            .Add('active', true)
        .BackToParent()
        .AddObject('')
            .Add('name', 'Project Beta')
            .Add('budget', 75000)
            .Add('active', false)
    .Finish(JsonResult, false);
```

### Adding Pre-Built Complex Objects (Distinguishing Feature)

One of the key distinguishing features of this library is the ability to add pre-built JsonObjects and JsonArrays without breaking the fluent chain. This allows you to build complex structures in separate procedures and seamlessly integrate them:

```al
var
    FluentBuilder: Codeunit "Fluent JSON Builder";
    AddressObject: JsonObject;
    ItemsArray: JsonArray;
    JsonResult: JsonObject;

// Build complex objects separately
AddressObject.Add('street', '123 Main St');
AddressObject.Add('city', 'Anytown');
AddressObject.Add('postalCode', '12345');

ItemsArray.Add('Milk');
ItemsArray.Add('Bread');
ItemsArray.Add('Eggs');

// Add them to the main structure without breaking fluency
FluentBuilder.New()
    .Add('name', 'John Doe')
    .Add('address', AddressObject)  // Pre-built object
    .Add('shoppingList', ItemsArray) // Pre-built array
    .Finish(JsonResult, false);

// Or build them in separate procedures
FluentBuilder.New()
    .Add('customer', 'Jane Smith')
    .Add('billingAddress', CreateAddressObject('456 Oak Ave', 'Springfield', '67890'))
    .Add('orderItems', CreateItemsArray('Laptop', 'Mouse', 'Keyboard'))
    .Finish(JsonResult, false);

local procedure CreateAddressObject(Street: Text; City: Text; PostalCode: Text): JsonObject
var
    AddressObj: JsonObject;
begin
    AddressObj.Add('street', Street);
    AddressObj.Add('city', City);
    AddressObj.Add('postalCode', PostalCode);
    exit(AddressObj);
end;

local procedure CreateItemsArray(Item1: Text; Item2: Text; Item3: Text): JsonArray
var
    ItemsArr: JsonArray;
begin
    ItemsArr.Add(Item1);
    ItemsArr.Add(Item2);
    ItemsArr.Add(Item3);
    exit(ItemsArr);
end;
```

This feature enables **modular JSON construction** where complex structures can be built in separate procedures and composed together, making the code more maintainable and reusable.

## API Reference

### Initialization Methods

| Method             | Description                               |
| ------------------ | ----------------------------------------- |
| `New()`            | Creates a new empty JSON object           |
| `Reset()`          | Resets the builder to uninitialized state |
| `Edit(JsonToken)`  | Edit an existing JsonToken                |
| `Edit(Json: Text)` | Edit an existing JSON string              |

### Adding Properties

| Method                            | Description                            |
| --------------------------------- | -------------------------------------- |
| `Add(Name: Text; Value: Variant)` | Add a named property to current object |
| `Add(Value: Variant)`             | Add an element to current array        |
| `AddObject(Name: Text)`           | Create and navigate to a new object    |
| `AddArray(Name: Text)`            | Create and navigate to a new array     |

### Navigation Methods

| Method                                                              | Description                         |
| ------------------------------------------------------------------- | ----------------------------------- |
| `Select(var Token: JsonToken; Name: Text; SetPointer: Boolean)`     | Select element by name              |
| `Select(var Token: JsonToken; Index: Integer; SetPointer: Boolean)` | Select array element by index       |
| `SelectPath(var Token: JsonToken; Path: Text; SetPointer: Boolean)` | Select element by dot notation path |
| `BackToRoot()`                                                      | Navigate back to root element       |
| `BackToParent()`                                                    | Navigate back to parent element     |
| `Check(Name: Text): Boolean`                                        | Check if element exists             |

### Modification Methods

| Method                                              | Description                    |
| --------------------------------------------------- | ------------------------------ |
| `ReplaceElement(ElementName: Text; Value: Variant)` | Replace existing element value |

### Output Methods

| Method                                                  | Description              |
| ------------------------------------------------------- | ------------------------ |
| `Finish(var JsonResult: JsonObject; Download: Boolean)` | Get result as JsonObject |
| `Finish(var JsonResult: JsonToken; Download: Boolean)`  | Get result as JsonToken  |
| `Finish(var JsonResult: Text; Download: Boolean)`       | Get result as JSON text  |

## Supported Data Types

The library automatically converts AL data types to their JSON equivalents:

- **Text/Code** → JSON String
- **Integer** → JSON Number
- **Text through `AddText`** → JSON String, also when the text looks like JSON (`Add` nests a text that parses as a JSON object or array)
- **Decimal** → JSON Number
- **BigInteger** → JSON Number
- **Duration** → JSON Number (milliseconds)
- **Enum and Option** → JSON Number (the ordinal, pass `Format(Value)` to write the name)
- **Boolean** → JSON Boolean
- **Date** → JSON String (ISO format)
- **DateTime** → JSON String (ISO format)
- **Time** → JSON String (ISO format)
- **Guid** → JSON String
- **JsonObject** → JSON Object (preserves fluent chain)
- **JsonArray** → JSON Array (preserves fluent chain)
- **JsonToken** → JSON Token (preserves fluent chain)

### Complex Data Type Integration

Unlike other JSON builders, this library maintains the fluent interface when adding complex data types. You can:

- **Add pre-built JsonObjects** without breaking the chain
- **Add pre-built JsonArrays** seamlessly
- **Call procedures that return JsonObjects/JsonArrays** directly in the fluent chain
- **Compose complex structures** from modular components

This enables **true modular JSON construction** where complex objects can be built in separate procedures and integrated without losing the fluent interface benefits.

## Advanced Features

### Path-Based Navigation

```al
var
    FluentBuilder: Codeunit "Fluent JSON Builder";
    SelectedToken: JsonToken;

// Navigate using dot notation
FluentBuilder.SelectPath(SelectedToken, 'employees.developers.0', true);
```

### Editing Existing JSON

```al
var
    FluentBuilder: Codeunit "Fluent JSON Builder";
    ExistingJson: Text;
    JsonResult: JsonObject;

ExistingJson := '{"name":"John","age":30}';

FluentBuilder.Edit(ExistingJson)
    .Add('email', 'john@example.com')
    .ReplaceElement('age', 31)
    .Finish(JsonResult, false);
```

### Download to File

```al
var
    FluentBuilder: Codeunit "Fluent JSON Builder";
    JsonText: Text;

FluentBuilder.New()
    .Add('data', 'example')
    .Finish(JsonText, true); // Downloads as JsonOutput.json
```

## Error Handling

The library includes comprehensive error handling:

- Validates nesting depth (maximum 20 levels)
- Checks for proper context (object vs array operations)
- Validates property names and element existence
- Provides clear error messages for debugging


## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the Unlicense - see the [UNLICENSE](UNLICENSE) file for details.

## Support

For issues, questions, or feature requests, please use the [GitHub Issues](https://github.com/Brad-Fullwood/AL-Fluent-JSON-Builder/issues) page.

## Changelog

### Version 1.0.0.0
- Initial release
- Fluent interface for JSON construction
- Support for nested objects and arrays
- Navigation and editing capabilities
- Comprehensive test coverage
