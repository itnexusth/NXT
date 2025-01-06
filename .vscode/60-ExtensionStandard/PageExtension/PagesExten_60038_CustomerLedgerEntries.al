pageextension 60038 "NXT Customer Ledger Entries" extends "Customer Ledger Entries"
{
    layout
    {
        addafter("BWK Sale Billing No.")
        {
            field("NXT Billing Completely"; Rec."NXT Billing Completely")
            {
                ApplicationArea = All;
                Caption = 'Billing Completely';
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