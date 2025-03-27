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
        addafter("Assembly BOM")
        {
            action("NXT_Import Lot Orders")
            {
                Caption = 'Import LOT Assembly';
                Image = Import;
                ApplicationArea = All;
                RunObject = xmlport "NXT Import Assembly Lot";
            }
        }

        addlast(Category_Order)
        {
            actionref("NXT_Import Lot Orders_Promoted"; "NXT_Import Lot Orders") { }
        }
    }

    var
        myInt: Integer;
}