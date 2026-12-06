namespace BFullwood.FluentJSONBuilder.App;

using System.Utilities;

codeunit 88001 "JSON Builder Impl"
{
    SingleInstance = true;
    InherentPermissions = x;
    Access = Internal;

    var
        JsonBuilderHelper: Codeunit "JSON Builder Helper";
        RootJsonData: JsonToken;
        CurrentJsonData: JsonToken;
        ParentStack: List of [JsonToken];
        IsInitialized: Boolean;
        CurrentNestingDepth: Integer;
        MaxNestingDepth: Integer;

    var // Error Labels


        NotInitializedErr: Label 'JSON Builder not initialized. Call Initialize() first.';
        ElementNotObjectErr: Label 'Current element is not a JSON object. Cannot add named properties.';
        ElementNotArrayErr: Label 'Current element is not a JSON array. Cannot add array elements.';
        InvalidPropertyNameErr: Label 'Property name cannot be empty.';
        MaxNestingDepthErr: Label 'Maximum nesting depth of %1 exceeded.', Comment = '%1 = Maximum nesting depth';
        NoJsonDataErr: Label 'No JSON data available.';
        JsonFileNameTxt: Label 'JsonOutput.json', Locked = true;

    internal procedure Initialize()
    begin
        this.Initialize('{}');
    end;

    internal procedure Reset()
    begin
        this.IsInitialized := false;
        this.CurrentNestingDepth := 0;
        // Clear the parent stack
        while this.ParentStack.Count() > 0 do
            this.ParentStack.RemoveAt(this.ParentStack.Count());
    end;

    internal procedure Initialize(JsonValue: Text)
    var
        JsonToken: JsonToken;
    begin
        JsonToken.ReadFrom(JsonValue);
        this.Initialize(JsonToken);
    end;

    internal procedure Initialize(var JsonToken: JsonToken)
    begin
        this.RootJsonData := JsonToken;
        this.CurrentJsonData := this.RootJsonData;
        this.IsInitialized := true;
        this.CurrentNestingDepth := 0;
        this.MaxNestingDepth := 20; // Increased to accommodate complex JSON structures
    end;

    internal procedure Add(Name: Text; Value: Variant)
    var
        CurrentContext: JsonToken;
    begin
        CurrentContext := this.GetCurrentContext();

        if CurrentContext.IsObject() then
            this.AddToObject(Name, Value)
        else
            Error(this.ElementNotObjectErr);
    end;

    internal procedure AddText(Name: Text; Value: Text)
    var
        TextValue: JsonValue;
    begin
        if not this.GetCurrentContext().IsObject() then
            Error(this.ElementNotObjectErr);
        this.ValidateObjectContext();
        this.ValidatePropertyName(Name);
        TextValue.SetValue(Value);
        this.CurrentJsonData.AsObject().Add(Name, TextValue);
    end;

    internal procedure Add(Value: Variant)
    var
        CurrentContext: JsonToken;
    begin
        CurrentContext := this.GetCurrentContext();
        if CurrentContext.IsArray() then
            this.AddToArray(Value)
        else
            Error(this.ElementNotArrayErr);
    end;


    internal procedure CreateObject(Name: Text): JsonToken
    var
        JsonObj: JsonObject;
        JsonToken: JsonToken;
    begin
        this.ValidateNestingDepth();
        this.IncrementNestingDepth();

        JsonObj.ReadFrom('{}');
        JsonToken := JsonObj.AsToken();

        case true of
            this.CurrentJsonData.IsObject():
                this.CurrentJsonData.AsObject().Add(Name, JsonToken);
            this.CurrentJsonData.IsArray():
                this.CurrentJsonData.AsArray().Add(JsonToken);
            else
                Error(this.ElementNotObjectErr);
        end;
        exit(JsonToken);
    end;

    internal procedure CreateArray(Name: Text): JsonToken
    var
        JsonArr: JsonArray;
        JsonToken: JsonToken;
    begin
        this.ValidateNestingDepth();
        this.IncrementNestingDepth();

        JsonArr.ReadFrom('[]');
        JsonToken := JsonArr.AsToken();

        case true of
            this.CurrentJsonData.IsObject():
                this.CurrentJsonData.AsObject().Add(Name, JsonToken);
            this.CurrentJsonData.IsArray():
                this.CurrentJsonData.AsArray().Add(JsonToken);
            else
                Error(this.ElementNotObjectErr);
        end;
        exit(JsonToken);
    end;

    internal procedure GetElement(ElementName: Text; var JsonToken: JsonToken): Boolean
    begin
        this.ValidateObjectContext();
        exit(this.CurrentJsonData.AsObject().Get(ElementName, JsonToken));
    end;

    internal procedure GetElementAt(ElementIndex: Integer; var JsonToken: JsonToken): Boolean
    var
        JsonArray: JsonArray;
    begin
        this.ValidateArrayContext();
        JsonArray := this.CurrentJsonData.AsArray();

        if (ElementIndex < 0) or (ElementIndex >= JsonArray.Count()) then
            exit(false);

        exit(JsonArray.Get(ElementIndex, JsonToken));
    end;

    internal procedure GetElementByPath(Path: Text; var JsonToken: JsonToken): Boolean
    var
        PathParts: List of [Text];
        CurrentToken: JsonToken;
        Part: Text;
        ArrayIndex: Integer;
    begin
        // Split path by dots (e.g., "items.0.recipient.address")
        PathParts := Path.Split('.');

        // Start from root
        CurrentToken := this.RootJsonData;

        // Navigate through each part of the path
        foreach Part in PathParts do begin
            if Part = '' then
                continue;

            // Check if it's an array index (numeric)
            if this.JsonBuilderHelper.TryCastToNumeric(Part) then begin
                if not CurrentToken.IsArray() then
                    exit(false);
                Evaluate(ArrayIndex, Part);
                if not CurrentToken.AsArray().Get(ArrayIndex, JsonToken) then
                    exit(false);
            end else begin
                // It's an object property
                if not CurrentToken.IsObject() then
                    exit(false);
                if not CurrentToken.AsObject().Get(Part, JsonToken) then
                    exit(false);
            end;

            CurrentToken := JsonToken;
        end;

        JsonToken := CurrentToken;
        exit(true);
    end;

    internal procedure SelectElement(var JsonToken: JsonToken)
    begin
        this.ParentStack.Add(this.CurrentJsonData);
        this.CurrentJsonData := JsonToken;
    end;

    internal procedure BackToRoot()
    begin
        this.CurrentJsonData := this.RootJsonData;
        this.CurrentNestingDepth := 0; // Reset to root level
        // Clear the parent stack
        while this.ParentStack.Count() > 0 do
            this.ParentStack.RemoveAt(this.ParentStack.Count());
    end;

    internal procedure BackToParent()
    var
        ParentToken: JsonToken;
    begin
        if this.ParentStack.Count() > 0 then begin
            this.ParentStack.Get(this.ParentStack.Count(), ParentToken);
            this.ParentStack.RemoveAt(this.ParentStack.Count());
            this.CurrentJsonData := ParentToken;
            this.DecrementNestingDepth();
        end;
    end;

    internal procedure ReplaceElement(ElementName: Text; Variant: Variant)
    begin
        this.ValidateObjectContext();
        this.ValidatePropertyName(ElementName);

        if this.ElementExists(ElementName) then
            this.CurrentJsonData.AsObject().Remove(ElementName);

        this.CurrentJsonData.AsObject().Add(ElementName, this.JsonBuilderHelper.GetJsonToken(Variant));
    end;

    internal procedure ToText(): Text
    var
        TextOutput: Text;
    begin
        this.ValidateInitialized();

        this.RootJsonData.WriteTo(TextOutput);

        TextOutput := TextOutput.TrimStart('"').TrimEnd('"');

        if TextOutput = 'null' then
            exit('');

        exit(TextOutput);
    end;

    internal procedure AsJsonToken(): JsonToken
    begin
        this.ValidateInitialized();
        exit(this.RootJsonData);
    end;

    internal procedure AsJsonObject(): JsonObject
    begin
        this.ValidateInitialized();
        exit(this.RootJsonData.AsObject());
    end;

    internal procedure DownloadToFile()
    var
        TempBlob: Codeunit "Temp Blob";
        JsonOutStream: OutStream;
        JsonInStream: InStream;
        TextOutput: Text;
        FileName: Text;
    begin
        this.ValidateInitialized();

        TextOutput := this.ToText();
        if TextOutput = '' then
            Error(this.NoJsonDataErr);

        TempBlob.CreateOutStream(JsonOutStream, TextEncoding::UTF8);
        JsonOutStream.Write(TextOutput);
        TempBlob.CreateInStream(JsonInStream, TextEncoding::UTF8);
        FileName := this.JsonFileNameTxt;
        DownloadFromStream(JsonInStream, 'JSON Export', '', '', FileName);
    end;

    local procedure AddToObject(Name: Text; Value: Variant)
    var
        JsonToken: JsonToken;
    begin
        this.ValidateObjectContext();
        this.ValidatePropertyName(Name);

        if this.JsonBuilderHelper.TryCastToObject(JsonToken, Value) or this.JsonBuilderHelper.TryCastToArray(JsonToken, Value) then
            this.CurrentJsonData.AsObject().Add(Name, JsonToken)
        else
            this.CurrentJsonData.AsObject().Add(Name, this.JsonBuilderHelper.GetJsonToken(Value));
    end;

    local procedure AddToArray(Value: Variant)
    var
        JsonToken: JsonToken;
    begin
        this.ValidateArrayContext();

        if this.JsonBuilderHelper.TryCastToObject(JsonToken, Value) or this.JsonBuilderHelper.TryCastToArray(JsonToken, Value) then
            this.CurrentJsonData.AsArray().Add(JsonToken)
        else
            this.CurrentJsonData.AsArray().Add(this.JsonBuilderHelper.GetJsonToken(Value));
    end;

    local procedure ElementExists(ElementName: Text): Boolean
    var
        JsonToken: JsonToken;
    begin
        this.ValidateObjectContext();
        exit(this.CurrentJsonData.AsObject().Get(ElementName, JsonToken));
    end;

    local procedure GetCurrentContext(): JsonToken
    begin
        this.ValidateInitialized();
        exit(this.CurrentJsonData);
    end;

    local procedure ValidateInitialized()
    begin
        if not this.IsInitialized then
            Error(this.NotInitializedErr);
    end;

    local procedure ValidateObjectContext()
    begin
        this.ValidateInitialized();
        if not this.CurrentJsonData.IsObject() then
            Error(this.ElementNotObjectErr);
    end;

    local procedure ValidateArrayContext()
    begin
        this.ValidateInitialized();
        if not this.CurrentJsonData.IsArray() then
            Error(this.ElementNotArrayErr);
    end;

    local procedure ValidatePropertyName(PropertyName: Text)
    begin
        if PropertyName = '' then
            Error(this.InvalidPropertyNameErr);
    end;

    local procedure ValidateNestingDepth()
    begin
        if this.CurrentNestingDepth >= this.MaxNestingDepth then
            Error(this.MaxNestingDepthErr, this.MaxNestingDepth);
    end;

    local procedure IncrementNestingDepth()
    begin
        this.CurrentNestingDepth += 1;
    end;

    local procedure DecrementNestingDepth()
    begin
        if this.CurrentNestingDepth > 0 then
            this.CurrentNestingDepth -= 1;
    end;

}
