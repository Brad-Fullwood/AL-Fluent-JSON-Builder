namespace BFullwood.FluentJSONBuilder.App;

using System.Utilities;

codeunit 88000 "Fluent JSON Builder"
{
    Access = Public;

    var
        JsonBuilderImpl: Codeunit "JSON Builder Impl";

    procedure New(): Codeunit "Fluent JSON Builder"
    begin
        this.JsonBuilderImpl.Initialize();
        exit(this);
    end;

    procedure Reset(): Codeunit "Fluent JSON Builder"
    begin
        this.JsonBuilderImpl.Reset();
        exit(this);
    end;

    procedure Edit(JsonToken: JsonToken): Codeunit "Fluent JSON Builder"
    begin
        this.JsonBuilderImpl.Initialize(JsonToken);
        exit(this);
    end;

    procedure Edit(Json: Text): Codeunit "Fluent JSON Builder"
    begin
        this.JsonBuilderImpl.Initialize(Json);
        exit(this);
    end;

    procedure Select(var SelectedToken: JsonToken; Index: Integer; SetPointer: Boolean): Codeunit "Fluent JSON Builder"
    begin
        this.JsonBuilderImpl.GetElementAt(Index, SelectedToken);

        if SetPointer then
            this.JsonBuilderImpl.SelectElement(SelectedToken);
        exit(this);
    end;

    procedure Select(var SelectedToken: JsonToken; Name: Text; SetPointer: Boolean): Codeunit "Fluent JSON Builder"
    begin
        this.JsonBuilderImpl.GetElement(Name, SelectedToken);

        if SetPointer then
            this.JsonBuilderImpl.SelectElement(SelectedToken);
        exit(this);
    end;

    procedure SelectPath(var SelectedToken: JsonToken; Path: Text; SetPointer: Boolean): Codeunit "Fluent JSON Builder"
    begin
        this.JsonBuilderImpl.GetElementByPath(Path, SelectedToken);

        if SetPointer then
            this.JsonBuilderImpl.SelectElement(SelectedToken);
        exit(this);
    end;

    procedure Check(Name: Text): Boolean
    var
        TmpToken: JsonToken;
    begin
        exit(this.JsonBuilderImpl.GetElement(Name, TmpToken));
    end;

    procedure BackToRoot(): Codeunit "Fluent JSON Builder"
    begin
        this.JsonBuilderImpl.BackToRoot();
        exit(this);
    end;

    procedure BackToParent(): Codeunit "Fluent JSON Builder"
    begin
        this.JsonBuilderImpl.BackToParent();
        exit(this);
    end;

    procedure ReplaceElement(ElementName: Text; Variant: Variant): Codeunit "Fluent JSON Builder"
    begin
        this.JsonBuilderImpl.ReplaceElement(ElementName, Variant);
        exit(this);
    end;

    procedure Add(Value: Variant): Codeunit "Fluent JSON Builder"
    begin
        this.JsonBuilderImpl.Add(Value);
        exit(this);
    end;

    procedure Add(Name: Text; Value: Variant): Codeunit "Fluent JSON Builder"
    begin
        if Name = '' then
            this.JsonBuilderImpl.Add(Value)
        else
            this.JsonBuilderImpl.Add(Name, Value);
        exit(this);
    end;

    /// <summary>
    /// Adds a property whose value is always written as a JSON string. Add writes a text that parses as a
    /// JSON object or array as nested JSON, so use AddText for text a user typed or that comes from data.
    /// </summary>
    /// <param name="Name">The property name.</param>
    /// <param name="Value">The text to write as a string.</param>
    /// <returns>The builder, for chaining.</returns>
    procedure AddText(Name: Text; Value: Text): Codeunit "Fluent JSON Builder"
    begin
        this.JsonBuilderImpl.AddText(Name, Value);
        exit(this);
    end;

    procedure AddObject(Name: Text): Codeunit "Fluent JSON Builder"
    var
        NewObjectToken: JsonToken;
    begin
        NewObjectToken := this.JsonBuilderImpl.CreateObject(Name);
        this.JsonBuilderImpl.SelectElement(NewObjectToken);
        exit(this);
    end;

    procedure AddArray(Name: Text): Codeunit "Fluent JSON Builder"
    var
        NewArrayToken: JsonToken;
    begin
        NewArrayToken := this.JsonBuilderImpl.CreateArray(Name);
        this.JsonBuilderImpl.SelectElement(NewArrayToken);
        exit(this);
    end;


    procedure Finish(var JsonResult: JsonObject; Download: Boolean)
    begin
        JsonResult := this.JsonBuilderImpl.AsJsonObject();
        if Download then
            this.JsonBuilderImpl.DownloadToFile();
    end;

    procedure Finish(var JsonResult: JsonToken; Download: Boolean)
    begin
        JsonResult := this.JsonBuilderImpl.AsJsonToken();
        if Download then
            this.JsonBuilderImpl.DownloadToFile();
    end;

    procedure Finish(var JsonResult: Text; Download: Boolean)
    begin
        JsonResult := this.JsonBuilderImpl.ToText();
        if Download then
            this.JsonBuilderImpl.DownloadToFile();
    end;

}
