tableextension 60011 "NXT Sales Invoice Line" extends "Sales Invoice Line"
{
    fields
    {
        // Customize...Edit By TP as 30-10-2024 ASB2410-0488
        field(60000; "NXT Select to Report"; Boolean)
        {
            DataClassification = ToBeClassified;
        }

        field(60001; "NXT Transfer Order"; Code[20])
        {
            Caption = 'NXT Transfer Order';
            DataClassification = ToBeClassified;
        }
    }

    var
        myInt: Integer;
}