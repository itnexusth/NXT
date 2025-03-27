tableextension 60031 "NXT Tracking Specification" extends "Tracking Specification"
{
    fields
    {
        field(60100; "NXT Quantity KG"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
            DecimalPlaces = 0 : 5;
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