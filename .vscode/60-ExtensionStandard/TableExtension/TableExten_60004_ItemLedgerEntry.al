tableextension 60004 "NXT Item Ledger Entry" extends "Item Ledger Entry"
{
    // Customize...Edit By TP as 15-10-2024 ASB2410-0248
    fields
    {
        field(60000; "NXT Yield %"; Decimal)
        {
            Caption = 'NXT Yield %';
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(60001; "NXT Costing Method"; Enum "Costing Method")
        {
            Caption = 'NXT Costing Method';
        }

        field(60002; "NXT Tab Document Line No."; Integer)
        {
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(60003; "NXT Sold Quantity"; Decimal)
        {
            Caption = 'Quantity Sold';
            DataClassification = ToBeClassified;
        }
        field(60004; "NXT Unsold Quantity"; Decimal)
        {
            Caption = 'Unsold Quantity';
            DataClassification = ToBeClassified;
        }
        field(60005; "NXT Consignment"; Boolean)
        {
            Caption = 'NXT Consignment';
            DataClassification = ToBeClassified;
        }

        field(60006; "NXT Document Line No."; Integer)
        {
            Caption = 'NXT Document Line No.';
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(60007; "NXT Base Unit of Measure"; Code[10])
        {
            Caption = 'NXT Base Unit of Measure';
            DataClassification = CustomerContent;
            TableRelation = "Unit of Measure";
            Editable = false;
        }

        // Customize...Edit By TP as 25-10-2024 ASB2410-0446
        field(60008; "NXT Unit Price"; Decimal)
        {
            Caption = 'Unit Price';
            DataClassification = CustomerContent;
        }

    }

    var
        myInt: Integer;
}