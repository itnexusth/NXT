pageextension 62008 "NXT_Sales Invoice List" extends "Sales Invoice List"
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