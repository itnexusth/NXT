pageextension 60004 "NXT Transfer Order" extends "Transfer Order"
{
    layout
    {
        // Customize...Edit By TP as 15-10-2024 ASB2410-0239
        addafter(TransferLines)
        {

            group(Consignment)
            {

                field("NXT Transfer to Customer No."; Rec."NXT Transfer to Customer No.")
                {
                    ApplicationArea = All;
                }
                field("NXT Customer Name"; Rec."NXT Customer Name")
                {
                    ApplicationArea = All;
                }
                field("NXT Customer Address"; Rec."NXT Customer Address")
                {
                    ApplicationArea = All;
                }
                field("NXT Customer Address 2"; Rec."NXT Customer Address 2")
                {
                    ApplicationArea = All;
                }
                field("NXT Customer City"; Rec."NXT Customer City")
                {
                    ApplicationArea = All;
                }
                field("NXT Customer Post Code"; Rec."NXT Customer Post Code")
                {
                    ApplicationArea = All;
                }
                field("NXT Head Office"; Rec."NXT Head Office")
                {
                    ApplicationArea = All;
                }
                field("NXT Branch Code"; Rec."NXT Branch Code")
                {
                    ApplicationArea = All;
                }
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