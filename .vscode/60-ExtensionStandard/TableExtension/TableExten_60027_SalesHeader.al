tableextension 60027 "NXT Sales Header" extends "Sales Header"
{
    fields
    {
        // Add changes to table fields here
        //Customize BW.WW LEK Wannarat 19-12-2024 
        field(60000; "NXT Complete Update Qty Ship"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = min("Sales Line"."NXT Update Qty to Ship" where("Document Type" = field("Document Type"),
                                                                        "Document No." = field("No.")));
        }
        //Customize BW.WW LEK Wannarat 19-12-2024 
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