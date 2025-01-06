tableextension 60025 "NXT Unit of Measure" extends "Unit of Measure"
{
    fields
    {
        // Add changes to table fields here
        field(60000; "NXT Convert Pack"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(60001; "NXT Convert KG"; Boolean)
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