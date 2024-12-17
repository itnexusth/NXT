tableextension 60014 "NXT Billing & Receipt Header" extends "BWK Billing & Receipt Header"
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