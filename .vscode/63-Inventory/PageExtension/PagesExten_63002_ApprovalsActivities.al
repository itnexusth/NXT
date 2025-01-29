pageextension 63002 "NXT BWK Warehouse Activities" extends "BWK Warehouse Activities"
{
    layout
    {
        addfirst(content)
        {
            cuegroup("Sales Order Shipment")
            {
                //Customize BW.WW LEK Wannarat 19-12-2024 
                field("NXT Sales Order Shipment"; Rec."NXT Sales Order Shipment")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "NXT Sales Order Shipment";
                }
                //Customize BW.WW LEK Wannarat 19-12-2024 
            }
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}