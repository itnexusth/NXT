pageextension 60002 "NXT Location" extends "Location Card"
{
    layout
    {
        // Customize...Edit By TP as 11-10-2024 ASB2410-0238
        addafter("Use As In-Transit")
        {
            field("NXT Consignment"; Rec."NXT Consignment")
            {
                ApplicationArea = All;
            }
            field("NXT Sell-to Customer No."; Rec."NXT Sell-to Customer No.")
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