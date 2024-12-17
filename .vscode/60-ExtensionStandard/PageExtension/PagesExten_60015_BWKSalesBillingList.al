pageextension 60015 "NXT Sales Billing List" extends "BWK Sales Billing List"
{
    layout
    {
        // Add changes to page layout here
        addafter("BWK Status")
        {
            field("NXT Billing Completely"; Rec."NXT Billing Completely")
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