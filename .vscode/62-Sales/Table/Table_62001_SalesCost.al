table 62001 "NXT Sales Cost"
{
    DataClassification = ToBeClassified;
    TableType = Temporary;

    fields
    {
        field(1; "No."; Code[20])
        {
        }
        field(2; "Line No."; Integer)
        {
        }
        field(3; "Item No."; Code[20])
        {
            TableRelation = Item."No.";
        }
        field(4; "Customer No."; Code[20])
        {
            TableRelation = Customer."No.";
        }
        field(5; "Posting Date"; Date)
        {
        }
        field(6; "Sales Amount"; Decimal)
        {
        }
        field(7; "Cost Amount"; Decimal)
        {
        }
        field(8; "Quantity"; Decimal)
        {
        }
        field(9; "Sales Person Code"; Code[20])
        {
        }
    }
    keys
    {
        key(Key1; "No.", "Line No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;

    trigger OnInsert()
    begin

    end;

    trigger OnModify()
    begin

    end;

    trigger OnDelete()
    begin

    end;

    trigger OnRename()
    begin

    end;

}