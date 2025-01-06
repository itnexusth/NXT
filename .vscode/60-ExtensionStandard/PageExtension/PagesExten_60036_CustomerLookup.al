pageextension 60036 "NXT_Customer Lookup" extends "Customer Lookup"
{
    layout
    {
        addafter("Salesperson Code")
        {
            field("NXT_Search Name"; Rec."NXT_Search Name")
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