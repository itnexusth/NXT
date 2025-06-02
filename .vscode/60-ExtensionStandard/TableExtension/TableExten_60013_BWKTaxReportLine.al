tableextension 60013 "NXT Tax Report Line" extends "BWK Tax Report Line"
{
    fields
    {
        // Add changes to table fields here
        field(60000; "NXT Ship to address"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(60001; "NXT Ship to"; Text[250])
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup(Customer."Search Name" where("No." = field("BWK Customer No.")));
        }
    }

    var
        myInt: Integer;
}