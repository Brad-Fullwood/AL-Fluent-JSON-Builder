namespace BFullwood.FluentJSONBuilder.Test;

/// <summary>
/// An enum with a gap in its ordinals, for the test that writes an enum value.
/// </summary>
enum 88013 "FJB Test Stage"
{
    Extensible = false;

    value(0; Open)
    {
        Caption = 'Open';
    }
    value(5; Shipped)
    {
        Caption = 'Shipped';
    }
}
