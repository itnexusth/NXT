tableextension 60029 "NXT_Sales Shipment Line" extends "Sales Shipment Line"
{
    fields
    {
        //Customize By Mongkol.T WCB2502-0042
        field(62000; "NXT_Ship-to Name"; Text[250])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Sales Shipment Header"."Ship-to Name" where("No." = field("Document No.")));
        }
        //Customize By Mongkol.T WCB2502-0042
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