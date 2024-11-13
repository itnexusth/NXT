tableextension 60006 "NXT Sales Line" extends "Sales Line"
{
    fields
    {
        // Customize...Edit By TP as 15-10-2024 ASB2410-0249
        field(60000; "NXT Select to Report"; Boolean)
        {
            DataClassification = ToBeClassified;
        }

        // Customize...Edit By TP as 29-10-2024 ASB2410-0487
        field(60001; "NXT Transfer Order"; Code[20])
        {
            // Editable = false;
            Caption = 'NXT Transfer Order';
            DataClassification = ToBeClassified;
        }
    }

    var
        myInt: Integer;
}