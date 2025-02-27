pageextension 62006 "NXT_Sales Order List" extends "Sales Order List"
{
    layout
    {
        addafter("Sell-to Customer Name")
        {
            field("NXT_Ship-to Name"; Rec."Ship-to Name")
            {
                ApplicationArea = All;
            }
        }
        addafter(Amount) //PT -- 25022025 -- WCB2502-0282
        {
            field("NXT Amount Including VAT"; Rec."Amount Including VAT")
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