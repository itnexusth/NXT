tableextension 60016 "NXT Cust. Ledger Entry" extends "Cust. Ledger Entry"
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