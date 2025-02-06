pageextension 62003 "NXT_PostSalesShipmentLines" extends "Posted Sales Shipment Lines"
{
    layout
    {
        addafter("Document No.")
        {
            field("Order No."; Rec."Order No.")
            {
                ApplicationArea = All;
            }
        }
        addafter(Description)
        {
            field("NXT_Description 2"; Rec."Description 2")
            {
                ApplicationArea = All;
            }
        }
        addafter("Sell-to Customer No.")
        {
            field("NXT_Ship-to Name"; Rec."NXT_Ship-to Name")
            {
                Caption = 'Ship-to Name';
                ApplicationArea = all;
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