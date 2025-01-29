tableextension 60028 "NXT Warehouse Basic Cue" extends "Warehouse Basic Cue"
{
    fields
    {
        // Add changes to table fields here
        //Customize BW.WW LEK Wannarat 19-12-2024 
        field(60000; "NXT Sales Order Shipment"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("Sales Line" where("Document Type" = const(Order),
                                                    "Completely Shipped" = const(false),
                                                    "NXT Update Qty to Ship" = const(false)));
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