pageextension 62006 "NXT_Sales Order List" extends "Sales Order List"
{
    layout
    {
        addafter("Sell-to Customer Name")
        {
            field("NXT_Ship-to Name"; Rec."Ship-to Name")
            {
                ApplicationArea = All;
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