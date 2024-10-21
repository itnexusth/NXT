tableextension 60004 "NXT Item Ledger Entry" extends "Item Ledger Entry"
{
    // Customize...Edit By TP as 15-10-2024 ASB2410-0248
    fields
    {
        field(60000; "NXT Sold Quantity"; Decimal)
        {
            Caption = 'Quantity Sold';
            DataClassification = ToBeClassified;
        }
        field(60001; "NXT Unsold Quantity"; Decimal)
        {
            Caption = 'Unsold Quantity';
            DataClassification = ToBeClassified;
        }
        field(60002; "NXT Consignment"; Boolean)
        {
            Caption = 'NXT Consignment';
            DataClassification = ToBeClassified;
        }
    }

    var
        myInt: Integer;
}