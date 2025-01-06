pageextension 60033 "NXT Posted Assembly Orders" extends "Posted Assembly Orders"
{
    layout
    {
        // Add changes to page layout here
        addafter("No.")
        {
            field("NXT Production Type"; Rec."NXT Production Type")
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