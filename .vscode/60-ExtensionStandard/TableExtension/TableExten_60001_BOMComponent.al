tableextension 60001 "NXT BOM Component" extends "BOM Component"
{
    fields
    {
        // Add changes to table fields here
        field(60000; "NXT Dissect Order Type"; Option)
        {
            Caption = 'NXT Dissect Order Series';
            DataClassification = CustomerContent;
            OptionMembers = " ","Consumption","Output";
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