tableextension 60006 "NXT Sales Line" extends "Sales Line"
{
    fields
    {
        // Customize...Edit By TP as 15-10-2024 ASB2410-0249
        field(60000; "NXT Select to Report"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
    }

    var
        myInt: Integer;
}