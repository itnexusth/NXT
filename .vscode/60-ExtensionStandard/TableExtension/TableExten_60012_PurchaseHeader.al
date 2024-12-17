tableextension 60012 "NXT Purchase Header" extends "Purchase Header"
{
    fields
    {
        // Add changes to table fields here
        field(60000; "NXT Shipping to Address"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = "Ship-to Address";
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