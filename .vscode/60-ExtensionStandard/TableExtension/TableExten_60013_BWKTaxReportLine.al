tableextension 60013 "NXT Tax Report Line" extends "BWK Tax Report Line"
{
    fields
    {
        // Add changes to table fields here
        field(60000; "NXT Ship to address"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
    }

    var
        myInt: Integer;
}