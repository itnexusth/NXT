pageextension 60024 "Assembly Orders" extends "Assembly Orders"
{
    layout
    {
        // Add changes to page layout here
        addafter("No.")
        {
            field("NXT Production Type"; Rec."NXT Production Type")
            {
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