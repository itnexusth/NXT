tableextension 60017 "NXT Item" extends Item
{
    fields
    {
        // Add changes to table fields here
        field(60000; "NXT Yield % Item Card"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(60001; "NXT Spec"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(60002; "NXT Setting Yield(%)"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
    }

    keys
    {
        // Add changes to keys here
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;
}