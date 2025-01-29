pageextension 62002 "NXT Sales Activities" extends "BWK Sales Activities"
{
    layout
    {
        // Add changes to page layout here
        addafter("SO-Released")
        {
         //Customize BW.WW LEK Wannarat 19-12-2024 
            field("NXT Sales Order Shipment";Rec."NXT Sales Order Shipment")
            {
                ApplicationArea = All;
                DrillDownPageId = "Sales Orders";
            }
         //Customize BW.WW LEK Wannarat 19-12-2024 
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}