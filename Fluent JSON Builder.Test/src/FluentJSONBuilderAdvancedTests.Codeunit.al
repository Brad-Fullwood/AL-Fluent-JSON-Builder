namespace BFullwood.FluentJSONBuilder.Test;

using BFullwood.FluentJSONBuilder.App;
using System.TestTools.TestRunner;
using System.TestLibraries.Utilities;

codeunit 88010 "Fluent JSON Builder Adv Tests"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    // [FEATURE] FluentJSONBuilder Advanced
    // [FEATURE] Deep nesting and arrays

    var
        FluentBuilder: Codeunit "Fluent JSON Builder";
        Assert: Codeunit "Library Assert";
        TestOutput: Codeunit "Test Output";


    [Test]
    procedure TestNestedObjectBuilding()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
        PropToken: JsonToken;
    begin
        this.FluentBuilder.New()
            .Add('name', 'John Doe')
            .AddObject('address')
                .Add('street', '123 Main St')
                .Add('city', 'Anytown')
                .AddObject('coordinates')
                    .Add('latitude', 40.7128)
                    .Add('longitude', -74.0060)
        .Finish(JsonResult, false);

        // [Then] Properties exist with expected values at correct levels
        this.Assert.IsTrue(JsonResult.Get('name', ValueToken), 'Root name property should exist');
        this.Assert.AreEqual('John Doe', ValueToken.AsValue().AsText(), 'Root name value should match');

        this.Assert.IsTrue(JsonResult.Get('address', ValueToken), 'Address object should exist');
        this.Assert.IsTrue(ValueToken.AsObject().Get('street', PropToken), 'Address should contain street property');
        this.Assert.AreEqual('123 Main St', PropToken.AsValue().AsText(), 'Street value should match');
        this.Assert.IsTrue(ValueToken.AsObject().Get('city', PropToken), 'Address should contain city property');
        this.Assert.AreEqual('Anytown', PropToken.AsValue().AsText(), 'City value should match');

        this.Assert.IsTrue(ValueToken.AsObject().Get('coordinates', ValueToken), 'Coordinates should exist');
        this.Assert.IsTrue(ValueToken.AsObject().Get('latitude', PropToken), 'Latitude should exist');
        this.Assert.AreEqual(40.7128, PropToken.AsValue().AsDecimal(), 'Latitude value should match');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestAddNestedJsonObject()
    var
        AddressObject: JsonObject;
        CoordinatesObject: JsonObject;
        JsonResult: JsonObject;
        ValueToken: JsonToken;
        PropToken: JsonToken;
    begin
        // [Scenario] Add nested JsonObject via overload and verify deep structure
        // [Given] Initialized builder and prepared nested JsonObjects

        CoordinatesObject.Add('latitude', 40.7128);
        CoordinatesObject.Add('longitude', -74.0060);

        AddressObject.Add('street', '123 Main St');
        AddressObject.Add('city', 'Anytown');
        AddressObject.Add('coordinates', CoordinatesObject);

        // [When] Adding name and the nested address object
        this.FluentBuilder.New()
            .Add('name', 'John Doe')
            .Add('address', AddressObject)
        .Finish(JsonResult, false);

        // [Then] Root and nested properties are present with expected values
        this.Assert.IsTrue(JsonResult.Get('name', ValueToken), 'Root name property should exist');
        this.Assert.AreEqual('John Doe', ValueToken.AsValue().AsText(), 'Root name value should match');

        this.Assert.IsTrue(JsonResult.Get('address', ValueToken), 'Address object should exist');
        this.Assert.IsTrue(ValueToken.AsObject().Get('street', PropToken), 'Address should contain street property');
        this.Assert.AreEqual('123 Main St', PropToken.AsValue().AsText(), 'Street value should match');
        this.Assert.IsTrue(ValueToken.AsObject().Get('city', PropToken), 'Address should contain city property');
        this.Assert.AreEqual('Anytown', PropToken.AsValue().AsText(), 'City value should match');

        this.Assert.IsTrue(ValueToken.AsObject().Get('coordinates', ValueToken), 'Coordinates should exist');
        this.Assert.IsTrue(ValueToken.AsObject().Get('latitude', PropToken), 'Latitude should exist');
        this.Assert.AreEqual(40.7128, PropToken.AsValue().AsDecimal(), 'Latitude value should match');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestArrayBuilding()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
        ItemToken: JsonToken;
    begin
        // [Scenario] Build array and append mixed string values
        // [Given] Initialized builder
        this.FluentBuilder.New()
            .Add('name', 'Shopping List')
            .AddArray('items')
                .Add('Milk')
                .Add('Bread')
                .Add('Eggs')
                .Add('12')
                .Add('true')
            .Finish(JsonResult, false);

        // [Then] Array exists with expected items and order
        this.Assert.IsTrue(JsonResult.Get('items', ValueToken), 'Items array should exist');
        this.Assert.AreEqual(5, ValueToken.AsArray().Count(), 'Array should contain 5 items');

        ValueToken.AsArray().Get(0, ItemToken);
        this.Assert.AreEqual('Milk', ItemToken.AsValue().AsText(), 'First item should be Milk');

        ValueToken.AsArray().Get(3, ItemToken);
        this.Assert.AreEqual('12', ItemToken.AsValue().AsText(), 'Fourth item should be 12');

        ValueToken.AsArray().Get(4, ItemToken);
        this.Assert.AreEqual('true', ItemToken.AsValue().AsText(), 'Fifth item should be true');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestAddJsonArray()
    var
        ItemsArray: JsonArray;
        JsonResult: JsonObject;
        ValueToken: JsonToken;
        ItemToken2: JsonToken;

    begin
        // [Scenario] Add pre-built JsonArray and verify contents
        // [Given] Initialized builder and a populated JsonArray

        ItemsArray.Add('Milk');
        ItemsArray.Add('Bread');
        ItemsArray.Add('Eggs');
        ItemsArray.Add(12);
        ItemsArray.Add(true);

        // [When] Add the array under 'items'
        this.FluentBuilder.New()
            .Add('name', 'Shopping List')
            .Add('items', ItemsArray)
        .Finish(JsonResult, false);

        // [Then] Array exists and retains all items and types
        this.Assert.IsTrue(JsonResult.Get('items', ValueToken), 'Items array should exist');
        this.Assert.AreEqual(5, ValueToken.AsArray().Count(), 'Array should contain 5 items');

        ValueToken.AsArray().Get(0, ItemToken2);
        this.Assert.AreEqual('Milk', ItemToken2.AsValue().AsText(), 'First item should be Milk');

        ValueToken.AsArray().Get(3, ItemToken2);
        this.Assert.AreEqual(12, ItemToken2.AsValue().AsInteger(), 'Fourth item should be 12');

        ValueToken.AsArray().Get(4, ItemToken2);
        this.Assert.AreEqual(true, ItemToken2.AsValue().AsBoolean(), 'Fifth item should be true');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestComplexNestedStructure()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
        ProjectToken: JsonToken;
        NameToken: JsonToken;
    begin
        // [Scenario] Complex structure with employees and projects arrays
        // [Given] Initialized builder

        // [When] Build employees with developers/managers and projects array of objects
        this.FluentBuilder.New()
            .Add('company', 'Contoso Ltd')
            .AddObject('employees')
                .AddArray('developers')
                    .Add('John Doe')
                    .Add('Jane Smith')
            .BackToRoot()
            .Select(ValueToken, 'employees', true)
            .AddArray('managers')
                .Add('Bob Johnson')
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

        // [Then] Arrays have expected counts and contents
        this.Assert.IsTrue(JsonResult.Get('company', ValueToken), 'Company property should exist');
        this.Assert.AreEqual('Contoso Ltd', ValueToken.AsValue().AsText(), 'Company name should match');
        this.Assert.IsTrue(JsonResult.Get('employees', ValueToken), 'Employees object should exist');
        this.Assert.IsTrue(ValueToken.AsObject().Get('developers', ValueToken), 'Developers array should exist');
        this.Assert.AreEqual(2, ValueToken.AsArray().Count(), 'Developers array should have 2 items');
        this.Assert.IsTrue(JsonResult.Get('projects', ValueToken), 'Projects array should exist');
        this.Assert.AreEqual(2, ValueToken.AsArray().Count(), 'Projects array should have 2 items');

        ValueToken.AsArray().Get(0, ProjectToken);
        this.Assert.IsTrue(ProjectToken.AsObject().Get('name', NameToken), 'First project should have name');
        this.Assert.AreEqual('Project Alpha', NameToken.AsValue().AsText(), 'First project name should match');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestAddNestedJsonString()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
    begin
        // [Scenario] Add nested JSON via strings and keep sibling arrays at root
        // [Given] Initialized builder
        this.FluentBuilder.New()
            .Add('company', 'Contoso Ltd')
            .Add('employees', '{"developers": ["John Doe", "Jane Smith"], "managers": ["Bob Johnson"]}')
            .Add('projects', '[{"name": "Project Alpha", "budget": 100000, "active": true}, {"name": "Project Beta", "budget": 75000, "active": false}]')
        .Finish(JsonResult, false);

        // [Then] Employees object and projects array exist at correct levels
        this.Assert.IsTrue(JsonResult.Get('company', ValueToken), 'Company property should exist');
        this.Assert.AreEqual('Contoso Ltd', ValueToken.AsValue().AsText(), 'Company name should match');

        this.Assert.IsTrue(JsonResult.Get('employees', ValueToken), 'Employees object should exist');
        this.Assert.IsTrue(ValueToken.AsObject().Get('developers', ValueToken), 'Developers array should exist');
        this.Assert.AreEqual(2, ValueToken.AsArray().Count(), 'Developers array should have 2 items');

        this.Assert.IsTrue(JsonResult.Get('projects', ValueToken), 'Projects array should exist');
        this.Assert.AreEqual(2, ValueToken.AsArray().Count(), 'Projects array should have 2 items');

        ValueToken.AsArray().Get(0, ValueToken);
        this.Assert.IsTrue(ValueToken.AsObject().Get('name', ValueToken), 'First project should have name');
        this.Assert.AreEqual('Project Alpha', ValueToken.AsValue().AsText(), 'First project name should match');
        this.RecordTestOutput();
    end;

    [Test]
    procedure TestMixedTypeArrayBuilding()
    var
        JsonResult: JsonObject;
        ValueToken: JsonToken;
        ItemToken: JsonToken;
        TestDate: Date;
        TestGuid: Guid;
    begin
        // [Scenario] Build array with mixed string-encoded primitives
        // [Given] Initialized builder and sample date/guid
        TestDate := 20241219D;
        TestGuid := CreateGuid();

        this.FluentBuilder.New()
            .Add('description', 'Mixed type array')
            .AddArray('mixedItems')
                .Add('String item')
                .Add('42')
                .Add('3.14')
                .Add('true')
                .Add(Format(TestDate, 0, 9))
                .Add(Format(TestGuid, 0, 9))
            .Finish(JsonResult, false);

        // [Then] Array contains all expected values in order
        this.Assert.IsTrue(JsonResult.Get('mixedItems', ValueToken), 'Mixed items array should exist');
        this.Assert.AreEqual(6, ValueToken.AsArray().Count(), 'Array should contain 6 items');

        ValueToken.AsArray().Get(0, ItemToken);
        this.Assert.AreEqual('String item', ItemToken.AsValue().AsText(), 'First item should be string');

        ValueToken.AsArray().Get(1, ItemToken);
        this.Assert.AreEqual('42', ItemToken.AsValue().AsText(), 'Second item should be string 42');

        ValueToken.AsArray().Get(2, ItemToken);
        this.Assert.AreEqual('3.14', ItemToken.AsValue().AsText(), 'Third item should be string 3.14');

        ValueToken.AsArray().Get(3, ItemToken);
        this.Assert.AreEqual('true', ItemToken.AsValue().AsText(), 'Fourth item should be string true');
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
