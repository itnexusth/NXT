tableextension 60014 "NXT Billing & Receipt Header" extends "BWK Billing & Receipt Header"
{
    fields
    {
        field(60000; "NXT Billing Completely"; Boolean)
        {
            Caption = 'Billing Completely';
            DataClassification = ToBeClassified;
        }
        field(60001; "NXT Remark"; Text[200])//PT -- 17032025 -- WCB2503-0220
        {
            DataClassification = ToBeClassified;
        }
    }

    var
        myInt: Integer;
}