tableextension 60007 "NXT Posted Item Journal Line" extends "BWK Posted ItemJournal Lines"
{
    fields
    {
        // Add changes to table fields 
        field(60000; "NXT Yield %"; Decimal)
        {
            Caption = 'NXT Yield %';
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(60001; "NXT Costing Method"; Enum "Costing Method")
        {
            Caption = 'NXT Costing Method';
            Editable = false;
        }


        //## Modify Standard Field
        //## End Modify Standard Field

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