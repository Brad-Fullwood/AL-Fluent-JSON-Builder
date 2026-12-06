namespace BFullwood.FluentJSONBuilder.App;

using System.Utilities;

codeunit 88002 "JSON Builder Helper"
{
    InherentPermissions = x;
    Access = Internal;

#pragma warning disable LC0010 // Complexity warnings are expected in this procedure due to length however it is easy to read.
    procedure GetJsonToken(Value: Variant): JsonToken

    var
        JsonValue: JsonValue;
        TextValue: Text;
        IntValue: Integer;
        BigIntValue: BigInteger;
        DurationValue: Duration;
        DecValue: Decimal;
        BoolValue: Boolean;
        DateTimeValue: DateTime;
        DateValue: Date;
        TimeValue: Time;
        GuidValue: Guid;
        JsonObjValue: JsonObject;
        JsonArrValue: JsonArray;
        JsonTokenValue: JsonToken;
        ValueTypeErr: Label 'Invalid value type provided to SetJsonValue.';
        CodeValue: Code[2048];
    begin
        // Uses exit at each case as some data types are not supported by JsonValue.SetValue()
        // This means each data type is handled in the same manor.
        case true of
            Value.IsText():
                begin
                    TextValue := Value;
                    // Try to parse as JSON object first
                    if this.TryCastToObject(JsonTokenValue, TextValue) then
                        exit(JsonTokenValue);
                    // Try to parse as JSON array
                    if this.TryCastToArray(JsonTokenValue, TextValue) then
                        exit(JsonTokenValue);
                    // Fall back to simple text value
                    JsonValue.SetValue(TextValue);
                    exit(JsonValue.AsToken());
                end;
            Value.IsCode():
                begin
                    CodeValue := Value;
                    JsonValue.SetValue(CodeValue);
                    exit(JsonValue.AsToken());
                end;
            Value.IsInteger():
                begin
                    IntValue := Value;
                    JsonValue.SetValue(IntValue);
                    exit(JsonValue.AsToken());
                end;
            Value.IsBigInteger():
                begin
                    BigIntValue := Value;
                    JsonValue.SetValue(BigIntValue);
                    exit(JsonValue.AsToken());
                end;
            Value.IsDuration():
                begin
                    // Written as the number of milliseconds, the same as JsonObject.Add writes a Duration.
                    DurationValue := Value;
                    JsonValue.SetValue(DurationValue);
                    exit(JsonValue.AsToken());
                end;
            Value.IsOption():
                begin
                    // An Option or Enum value is written as its ordinal number. Pass Format(Value) to write its name.
                    IntValue := Value;
                    JsonValue.SetValue(IntValue);
                    exit(JsonValue.AsToken());
                end;
            Value.IsDecimal():
                begin
                    DecValue := Value;
                    JsonValue.SetValue(DecValue);
                    exit(JsonValue.AsToken());
                end;
            Value.IsBoolean():
                begin
                    BoolValue := Value;
                    JsonValue.SetValue(BoolValue);
                    exit(JsonValue.AsToken());
                end;
            Value.IsDateTime():
                begin
                    DateTimeValue := Value;
                    JsonValue.SetValue(DateTimeValue);
                    exit(JsonValue.AsToken());
                end;
            Value.IsDate():
                begin
                    DateValue := Value;
                    JsonValue.SetValue(DateValue);
                    exit(JsonValue.AsToken());
                end;
            Value.IsTime():
                begin
                    TimeValue := Value;
                    JsonValue.SetValue(CreateDateTime(DMY2Date(1, 1, 1900), TimeValue));
                    exit(JsonValue.AsToken());
                end;
            Value.IsGuid():
                begin
                    GuidValue := Value;
                    JsonValue.SetValue(Format(GuidValue));
                    exit(JsonValue.AsToken());
                end;
            Value.IsJsonObject():
                begin
                    JsonObjValue := Value;
                    exit(JsonObjValue.AsToken());
                end;
            Value.IsJsonArray():
                begin
                    JsonArrValue := Value;
                    exit(JsonArrValue.AsToken());
                end;
            Value.IsJsonToken():
                begin
                    JsonTokenValue := Value;
                    exit(JsonTokenValue);
                end;
            else
                Error(ValueTypeErr);
        end;
    end;
#pragma warning restore LC0010

    /// <summary>
    /// Tries to cast a text value to a JSON object.
    /// </summary>
    /// <param name="JsonToken">Output JSON token if successful.</param>
    /// <param name="Value">The text value to cast.</param>
    [TryFunction]
    procedure TryCastToObject(var JsonToken: JsonToken; Value: Text)
    var
        JsonObj: JsonObject;
    begin
        JsonObj.ReadFrom(Value);
        JsonToken := JsonObj.AsToken();
    end;

    /// <summary>
    /// Tries to cast a text value to a JSON array.
    /// </summary>
    /// <param name="JsonToken">Output JSON token if successful.</param>
    /// <param name="Value">The text value to cast.</param>
    [TryFunction]
    procedure TryCastToArray(var JsonToken: JsonToken; Value: Text)
    var
        JsonArr: JsonArray;
    begin
        JsonArr.ReadFrom(Value);
        JsonToken := JsonArr.AsToken();
    end;

    procedure TryCastToNumeric(Value: Text): Boolean
    var
        i: Integer;
    begin
        exit(Evaluate(i, Value));
    end;

}
