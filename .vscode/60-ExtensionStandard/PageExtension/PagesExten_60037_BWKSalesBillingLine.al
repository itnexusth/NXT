pageextension 60037 "NXT Sales Billing Subform" extends "BWK Sales Billing Subform"
{
    layout
    {
        addbefore("BWK Source Document Type")
        {
            field("NXT Billing Completely"; Rec."NXT Billing Completely")
            {
                Caption = 'Billing Completely';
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