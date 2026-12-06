namespace BFullwood.FluentJSONBuilder.Test;

using BFullwood.FluentJSONBuilder.App;
using System.TestTools.TestRunner;
using System.TestLibraries.Utilities;

codeunit 88011 "Fluent JSON Builder Tests"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    //     // [FEATURE] FluentJSONBuilder
    //     // [FEATURE] JSON construction
    //     // [FEATURE] Fluent chaining API
    //     // Basic unit tests covering initialization, scalar/typed adds, JSON text adds,
    //     // element access, replace operations, array indexing, and error paths.

    var
        FluentBuilder: Codeunit "Fluent JSON Builder";
        Assert: Codeunit "Library Assert";
        TestOutput: Codeunit "Test Output";

    [Test]
    procedure TestInitialize()
    var
        JsonText: Text;
    begin
        // [Scenario] New creates an empty JSON object
        // [Given] A new builder
        this.FluentBuilder.New()
            .Finish(JsonText, false);

        // [Then] Resulting JSON is an empty object
        this.Assert.AreEqual('{}', JsonText, 'New should create empty JSON object');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestAddString()
    var
        JsonResult: JsonObject;
        JsonText: Text;
        ValueToken: JsonToken;
    begin
        // [Scenario] Adding string properties at root
        // [Given] Initialized builder


        // [When] Adding two string properties
        this.FluentBuilder.New()
            .Add('name', 'John Doe')
            .Add('email', 'john@example.com')
            .Finish(JsonResult, false);

        // [Then] Properties exist with expected values
        this.Assert.IsTrue(JsonResult.Get('name', ValueToken), 'String property should be added');
        this.Assert.AreEqual('John Doe', ValueToken.AsValue().AsText(), 'String value should match');

        this.Assert.IsTrue(JsonResult.Get('email', ValueToken), 'Email property should be added');
        this.Assert.AreEqual('john@example.com', ValueToken.AsValue().AsText(), 'Email value should match');

        // Test JSON text output
        this.FluentBuilder.New();
        this.FluentBuilder
            .Add('test', 'value');
        this.FluentBuilder.Finish(JsonText, false);

        this.Assert.IsTrue(StrPos(JsonText, '"test"') > 0, 'JSON text should contain property name');
        this.Assert.IsTrue(StrPos(JsonText, '"value"') > 0, 'JSON text should contain property value');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestAddInteger()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
    begin
        // [Scenario] Add integer properties at root
        // [Given] Initialized builder
        this.FluentBuilder.New()
            .Add('age', 30)
            .Add('count', 0)
            .Add('negative', -5)
            .Finish(JsonResult, false);

        // [Then] Integers exist with expected values
        this.Assert.IsTrue(JsonResult.Get('age', ValueToken), 'Age property should be added');
        this.Assert.AreEqual(30, ValueToken.AsValue().AsInteger(), 'Age value should match');

        this.Assert.IsTrue(JsonResult.Get('count', ValueToken), 'Count property should be added');
        this.Assert.AreEqual(0, ValueToken.AsValue().AsInteger(), 'Count value should be zero');

        this.Assert.IsTrue(JsonResult.Get('negative', ValueToken), 'Negative property should be added');
        this.Assert.AreEqual(-5, ValueToken.AsValue().AsInteger(), 'Negative value should match');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestAddDecimal()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
    begin
        // [Scenario] Add decimal properties at root
        // [Given] Initialized builder
        this.FluentBuilder.New()
            .Add('price', 99.99)
            .Add('weight', 1.5)
            .Add('zero', 0.0)
            .Finish(JsonResult, false);

        this.Assert.IsTrue(JsonResult.Get('price', ValueToken), 'Price property should be added');
        this.Assert.AreEqual(99.99, ValueToken.AsValue().AsDecimal(), 'Price value should match');

        this.Assert.IsTrue(JsonResult.Get('weight', ValueToken), 'Weight property should be added');
        this.Assert.AreEqual(1.5, ValueToken.AsValue().AsDecimal(), 'Weight value should match');

        this.Assert.IsTrue(JsonResult.Get('zero', ValueToken), 'Zero property should be added');
        this.Assert.AreEqual(0.0, ValueToken.AsValue().AsDecimal(), 'Zero value should match');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestAddBigIntegerDurationAndEnum()
    var
        Expected: JsonObject;
        BigValue: BigInteger;
        Elapsed: Duration;
        Stage: Enum "FJB Test Stage";
        Choice: Option First,Second,Third;
        ExpectedText: Text;
        JsonText: Text;
    begin
        // [Scenario] BigInteger and Duration are written as JsonObject.Add writes them, an enum or option as its ordinal
        // [Given] A value of each type
        BigValue := 9007199254740993L;
        Elapsed := 90061000;
        Stage := Stage::Shipped;
        Choice := Choice::Third;
        Expected.Add('big', BigValue);
        Expected.Add('elapsed', Elapsed);
        Expected.Add('stage', Stage.AsInteger());
        Expected.Add('choice', 2);
        Expected.WriteTo(ExpectedText);

        // [When] The builder adds them
        this.FluentBuilder.New()
            .Add('big', BigValue)
            .Add('elapsed', Elapsed)
            .Add('stage', Stage)
            .Add('choice', Choice)
            .Finish(JsonText, false);

        // [Then] The JSON text is the same
        this.Assert.AreEqual(ExpectedText, JsonText, 'BigInteger, Duration, enum and option values should match JsonObject.Add');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestAddTextKeepsJsonLookingTextAsString()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
    begin
        // [Scenario] AddText writes a text that looks like JSON as a string
        // [Given] A text a user could type
        this.FluentBuilder.New()
            .AddText('note', '[1, 2]')
            .AddText('other', '{"a": 1}')
            .AddText('plain', 'hello')
            .Finish(JsonResult, false);

        // [Then] Each value is a JSON string holding the text unchanged
        this.Assert.IsTrue(JsonResult.Get('note', ValueToken), 'Note property should be added');
        this.Assert.IsTrue(ValueToken.IsValue(), 'Note should be a value, not an array');
        this.Assert.AreEqual('[1, 2]', ValueToken.AsValue().AsText(), 'Note text should be unchanged');
        this.Assert.IsTrue(JsonResult.Get('other', ValueToken), 'Other property should be added');
        this.Assert.IsTrue(ValueToken.IsValue(), 'Other should be a value, not an object');
        this.Assert.AreEqual('{"a": 1}', ValueToken.AsValue().AsText(), 'Other text should be unchanged');
        this.Assert.IsTrue(JsonResult.Get('plain', ValueToken), 'Plain property should be added');
        this.Assert.AreEqual('hello', ValueToken.AsValue().AsText(), 'Plain text should be unchanged');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestAddBoolean()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
    begin
        // [Scenario] Add boolean properties at root
        // [Given] Initialized builder
        this.FluentBuilder.New()
            .Add('active', true)
            .Add('disabled', false)
            .Finish(JsonResult, false);

        // [Then] Booleans exist with expected values
        this.Assert.IsTrue(JsonResult.Get('active', ValueToken), 'Active property should be added');
        this.Assert.AreEqual(true, ValueToken.AsValue().AsBoolean(), 'Active value should be true');

        this.Assert.IsTrue(JsonResult.Get('disabled', ValueToken), 'Disabled property should be added');
        this.Assert.AreEqual(false, ValueToken.AsValue().AsBoolean(), 'Disabled value should be false');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestFluentChaining()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
    begin
        this.FluentBuilder.New()
            .Add('name', 'Test User')
            .Add('id', 123)
            .Add('score', 95.5)
            .Add('verified', true)
            .Add('email', 'test@example.com')
            .Add('retries', 3)
            .Finish(JsonResult, false);

        this.Assert.IsTrue(JsonResult.Get('name', ValueToken), 'Name should be added');
        this.Assert.AreEqual('Test User', ValueToken.AsValue().AsText(), 'Name value should match');

        this.Assert.IsTrue(JsonResult.Get('id', ValueToken), 'ID should be added');
        this.Assert.AreEqual(123, ValueToken.AsValue().AsInteger(), 'ID value should match');

        this.Assert.IsTrue(JsonResult.Get('score', ValueToken), 'Score should be added');
        this.Assert.AreEqual(95.5, ValueToken.AsValue().AsDecimal(), 'Score value should match');

        this.Assert.IsTrue(JsonResult.Get('verified', ValueToken), 'Verified should be added');
        this.Assert.AreEqual(true, ValueToken.AsValue().AsBoolean(), 'Verified value should match');

        this.Assert.IsTrue(JsonResult.Get('email', ValueToken), 'Email should be added');
        this.Assert.AreEqual('test@example.com', ValueToken.AsValue().AsText(), 'Email value should match');

        this.Assert.IsTrue(JsonResult.Get('retries', ValueToken), 'Retries should be added');
        this.Assert.AreEqual(3, ValueToken.AsValue().AsInteger(), 'Retries value should match');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestArrayBuilding()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
        ItemToken: JsonToken;
    begin
        // [Scenario] Build array and verify content and order
        // [Given] Initialized builder


        // [When] Create array and add items
        this.FluentBuilder.New()
            .AddArray('items')
                .Add('item1')
                .Add('item2')
                .Add('123')
            .Finish(JsonResult, false);

        // [Then] Array exists with expected count and values
        this.Assert.IsTrue(JsonResult.Get('items', ValueToken), 'Items array should be added');
        this.Assert.IsTrue(ValueToken.IsArray(), 'Items should be an array');
        this.Assert.AreEqual(3, ValueToken.AsArray().Count(), 'Array should contain 3 items');

        ValueToken.AsArray().Get(0, ItemToken);
        this.Assert.AreEqual('item1', ItemToken.AsValue().AsText(), 'First item should be item1');

        ValueToken.AsArray().Get(2, ItemToken);
        this.Assert.AreEqual('123', ItemToken.AsValue().AsText(), 'Third item should be 123');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestAddJsonObject()
    var
        AddressObject: JsonObject;
        JsonResult: JsonObject;
        ValueToken: JsonToken;
    begin
        // [Scenario] Add pre-built JsonObject as property
        // [Given] Initialized builder and prepared object


        AddressObject.Add('street', '123 Main St');
        AddressObject.Add('city', 'Anytown');

        // [When] Add name and address
        this.FluentBuilder.New()
            .Add('name', 'John Doe')
            .Add('address', AddressObject)
            .Finish(JsonResult, false);

        // [Then] Address is an object with expected fields
        this.Assert.IsTrue(JsonResult.Get('name', ValueToken), 'Name should be added');
        this.Assert.AreEqual('John Doe', ValueToken.AsValue().AsText(), 'Name value should match');

        this.Assert.IsTrue(JsonResult.Get('address', ValueToken), 'Address object should be added');
        this.Assert.IsTrue(ValueToken.IsObject(), 'Address should be an object');
        this.Assert.IsTrue(ValueToken.AsObject().Get('street', ValueToken), 'Address should have street property');
        this.Assert.AreEqual('123 Main St', ValueToken.AsValue().AsText(), 'Street value should match');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestAddJsonArray()
    var
        ItemsArray: JsonArray;
        JsonResult: JsonObject;
        ValueToken: JsonToken;
        ItemToken: JsonToken;
    begin
        // [Scenario] Add pre-built JsonArray property and verify
        // [Given] Initialized builder and populated JsonArray


        ItemsArray.Add('item1');
        ItemsArray.Add('item2');
        ItemsArray.Add(123);

        // [When] Add items array
        this.FluentBuilder.New()
            .Add('items', ItemsArray)
            .Finish(JsonResult, false);

        // [Then] Items array exists with expected values/types
        this.Assert.IsTrue(JsonResult.Get('items', ValueToken), 'Items array should be added');
        this.Assert.IsTrue(ValueToken.IsArray(), 'Items should be an array');
        this.Assert.AreEqual(3, ValueToken.AsArray().Count(), 'Array should contain 3 items');

        ValueToken.AsArray().Get(0, ItemToken);
        this.Assert.AreEqual('item1', ItemToken.AsValue().AsText(), 'First item should be item1');

        ValueToken.AsArray().Get(2, ItemToken);
        this.Assert.AreEqual(123, ItemToken.AsValue().AsInteger(), 'Third item should be 123');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestAddJsonString()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
    begin

        // [When] Add address via JSON text, then add items at root
        this.FluentBuilder.New()
            .Add('name', 'John Doe')
            .Add('address', '{"street": "123 Main St", "city": "Anytown"}')
            .Add('items', '["item1", "item2", 123]')
            .Finish(JsonResult, false);

        // [Then] Address is object, items is array at root
        this.Assert.IsTrue(JsonResult.Get('name', ValueToken), 'Name should be added');
        this.Assert.AreEqual('John Doe', ValueToken.AsValue().AsText(), 'Name value should match');

        this.Assert.IsTrue(JsonResult.Get('address', ValueToken), 'Address object should be added');
        this.Assert.IsTrue(ValueToken.IsObject(), 'Address should be an object');
        this.Assert.IsTrue(ValueToken.AsObject().Get('street', ValueToken), 'Address should have street property');
        this.Assert.AreEqual('123 Main St', ValueToken.AsValue().AsText(), 'Street value should match');

        this.Assert.IsTrue(JsonResult.Get('items', ValueToken), 'Items array should be added');
        this.Assert.IsTrue(ValueToken.IsArray(), 'Items should be an array');
        this.Assert.AreEqual(3, ValueToken.AsArray().Count(), 'Array should contain 3 items');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestElementAccess()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
        Selected: JsonToken;
    begin
        // [Scenario] Navigate to scalar and object elements via Select
        // [Given] Builder with scalar and nested object
        this.FluentBuilder.New()
            .Add('name', 'John Doe')
            .AddObject('address')
                .Add('street', '123 Main St')
                .Add('city', 'Anytown')
            .Finish(JsonResult, false);

        // [When] Access scalar element by Select(Name,false)
        this.FluentBuilder.New()
            .Edit(JsonResult.AsToken())
            .Select(Selected, 'name', false);
        // [Then] Correct scalar value
        this.Assert.AreEqual('John Doe', Selected.AsValue().AsText(), 'Element access should return correct value');

        // [When] Access nested object by Select('address', false)
        this.FluentBuilder.New()
            .Edit(JsonResult.AsToken())
            .Select(Selected, 'address', false);
        JsonResult := Selected.AsObject();

        // [Then] Object contains expected field
        this.Assert.IsTrue(JsonResult.Get('street', ValueToken), 'Address should have street property');
        this.Assert.AreEqual('123 Main St', ValueToken.AsValue().AsText(), 'Street value should match');
        this.RecordTestOutput();
    end;


    [Test]
    procedure TestElementExists()
    var
        Exists: Boolean;
        JsonResult: JsonObject;
    begin
        // [Scenario] Check element existence
        // [Given] Builder with a 'name' property
        this.FluentBuilder.New()
        .Add('name', 'John Doe')
        .Finish(JsonResult, false);

        // [When] Query existing element
        Exists := this.FluentBuilder.Check('name');

        // [Then] True for existing element
        this.Assert.IsTrue(Exists, 'Element should exist');

        // [When] Query non-existent element
        Exists := this.FluentBuilder.Check('nonexistent');

        // [Then] False for non-existent element
        this.Assert.IsFalse(Exists, 'Non-existent element should not exist');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestElementAtAccess()
    var
        ValueToken: JsonToken;
        ItemsToken: JsonToken;
        JsonResult: JsonObject;
    begin
        // [Scenario] Access array element by index via Select
        // [Given] Builder with an array of three items
        this.FluentBuilder.New()
            .AddArray('items')
                .Add('item1')
                .Add('item2')
                .Add('item3')
            .Finish(JsonResult, false);

        // [When] Select first element (index 0)
        this.FluentBuilder.New()
            .Edit(JsonResult.AsToken())
            .Select(ItemsToken, 'items', true)
            .Select(ValueToken, 0, false);

        // [Then] Value is 'item1'
        this.Assert.AreEqual('item1', ValueToken.AsValue().AsText(), 'First array item should be item1');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestReplaceElement()
    var
        ValueToken: JsonToken;
        JsonResult: JsonObject;
    begin
        // [Scenario] Replace scalar element value
        // [Given] Builder with a 'name' property
        this.FluentBuilder.New()
            .Add('name', 'Original Name')
            .Finish(JsonResult, false);

        // [When] Replace 'name' with a new scalar value
        this.FluentBuilder.New()
            .Edit(JsonResult.AsToken())
            .ReplaceElement('name', 'New Name')
            .Select(ValueToken, 'name', false)
            .Finish(JsonResult, false);

        // [Then] Value reflects replacement
        this.Assert.AreEqual('New Name', ValueToken.AsValue().AsText(), 'Element should be replaced');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestMultipleInitializeCalls()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
    begin
        // [Scenario] Re-initialize resets previous state
        // [Given] Builder initialized and populated
        this.FluentBuilder.New()
            .Add('first', 'value1')
            .Finish(JsonResult, false);

        // [When] New and add new property
        this.FluentBuilder.New()
            .Add('second', 'value2')
            .Finish(JsonResult, false);

        // [Then] Only second property exists
        this.Assert.IsFalse(JsonResult.Get('first', ValueToken), 'First property should not exist after second New');
        this.Assert.IsTrue(JsonResult.Get('second', ValueToken), 'Second property should exist');
        this.Assert.AreEqual('value2', ValueToken.AsValue().AsText(), 'Second value should match');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestAddJsonArrayTextKeepsScope()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
    begin
        // [When] Add('arr', '[1,2]') then Add('rootProp','x')
        this.FluentBuilder.New()
            .Add('arr', '[1,2]')
            .Add('rootProp', 'x')
            .Finish(JsonResult, false);

        // [Then] 'arr' is an array at root and 'rootProp' exists at root
        this.Assert.IsTrue(JsonResult.Get('arr', ValueToken), 'Array should exist at root');
        this.Assert.AreEqual(2, ValueToken.AsArray().Count(), 'Array length should be 2');
        this.Assert.IsTrue(JsonResult.Get('rootProp', ValueToken), 'Root property should exist');
        this.Assert.AreEqual('x', ValueToken.AsValue().AsText(), 'Root property value should match');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestAddDateAndDateTime()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
        TestDate: Date;
        TestDateTime: DateTime;
    begin
        // [Scenario] Adding Date and DateTime values
        // [Given] Initialized builder and sample Date/DateTime
        TestDate := 20250115D;
        TestDateTime := CreateDateTime(20250115D, 101500T);

        this.FluentBuilder.New()
            .Add('theDate', TestDate)
            .Add('theDateTime', TestDateTime)
            .Finish(JsonResult, false);

        // [Then] Properties exist as JSON values
        this.Assert.IsTrue(JsonResult.Get('theDate', ValueToken), 'Date should exist');
        this.Assert.IsTrue(ValueToken.IsValue(), 'Date should be a value');

        this.Assert.IsTrue(JsonResult.Get('theDateTime', ValueToken), 'DateTime should exist');
        this.Assert.IsTrue(ValueToken.IsValue(), 'DateTime should be a value');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestElementAtOnObjectErrors()
    var
        Dummy: JsonToken;
    begin
        // [Scenario] Select(index) on object errors
        // [Given] Builder with root object
        this.FluentBuilder.New();

        // [When] Calling Select(Dummy,0,false)
        // [Then] Error about element not being an array
        asserterror this.FluentBuilder.Select(Dummy, 0, false);
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestElementOnArrayErrors()
    var
        Dummy: JsonToken;
    begin
        // [Scenario] Select(name) on array errors
        // [Given] Builder initialized as array
        this.FluentBuilder.Edit('[]');

        // [When] Calling Select('x')
        // [Then] Error about element not being an object
        asserterror this.FluentBuilder.Select(Dummy, 'x', false);
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestDownloadToFileErrorWhenEmpty()
    var
        LocalBuilder: Codeunit "Fluent JSON Builder";
        DummyText: Text;
    begin
        // [Scenario] Finish(Download=true) errors with no JSON data
        // [Given] Uninitialized builder
        LocalBuilder.Reset();

        // [When] Finish is called with Download=true
        // [Then] Error about no JSON data available
        asserterror LocalBuilder.Finish(DummyText, true);
    end;

    [Test]
    procedure TestReplaceElementWithObjectAndArrayText()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
        RootToken: JsonToken;
    begin
        // [Scenario] ReplaceElement with object and array JSON text
        // [Given] A property 'prop' with scalar value
        this.FluentBuilder.New()
        .Add('prop', 'old')
        .ReplaceElement('prop', '{"a":1}')
            .Finish(JsonResult, false);

        this.Assert.IsTrue(JsonResult.Get('prop', ValueToken), 'Prop should exist');
        this.Assert.IsTrue(ValueToken.IsObject(), 'Prop should be object after replace');

        this.FluentBuilder.ReplaceElement('prop', '[1,2]')
            .Finish(RootToken, false);

        // [Then] Prop becomes object then becomes array of expected size
        this.Assert.IsTrue(JsonResult.Get('prop', ValueToken), 'Prop should exist');
        this.Assert.IsTrue(ValueToken.IsArray(), 'Prop should be array after replace');
        this.Assert.AreEqual(2, ValueToken.AsArray().Count(), 'Array length should be 2');
        this.RecordTestOutput();
    end;

    local procedure RecordTestOutput()
    var
        OutputNode: Codeunit "Test Output Json";
        OutputText: Text;
    begin
        this.FluentBuilder.Finish(OutputText, false);
        OutputNode := this.TestOutput.TestData();
        OutputNode.Add('Actual', OutputText);
    end;
}

