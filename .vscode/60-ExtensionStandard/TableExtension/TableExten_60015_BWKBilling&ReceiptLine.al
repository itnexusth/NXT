tableextension 60015 "NXT Billing & Receipt Line" extends "BWK Billing & Receipt Line"
{
    fields
    {
        field(60000; "NXT Billing Completely"; Boolean)
        {
            Caption = 'Billing Completely';
            DataClassification = ToBeClassified;
        }
    }

    var
        myInt: Integer;
}