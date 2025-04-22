pageextension 60046 "NXT_Purchase Order List" extends "Purchase Order List"
{
    layout
    {
        addafter("BWK Head Office")
        {
            field("NXT Shipping to Address"; Rec."NXT Shipping to Address")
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