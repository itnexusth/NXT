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
        addafter("BWK Bill/Pay-to Post Code")//PT -- 17032025 -- WCB2503-0220
        {
            field("NXT Remark"; Rec."NXT Remark")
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