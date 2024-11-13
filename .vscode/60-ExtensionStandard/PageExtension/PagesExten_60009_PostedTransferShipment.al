pageextension 60009 "NXT Posted Transfer Shipment" extends "Posted Transfer Shipment"
{
    layout
    {
        // Customize...Edit By TP as 15-10-2024 ASB2410-0373
        addafter("Foreign Trade")
        {
            group(Consignment)
            {
                field("NXT Transfer to Customer No."; Rec."NXT Transfer to Customer No.")
                {
                    Editable = False;
                    ApplicationArea = All;
                }
                field("NXT Customer Name"; Rec."NXT Customer Name")
                {
                    Editable = False;
                    ApplicationArea = All;
                }
                field("NXT Customer Address"; Rec."NXT Customer Address")
                {
                    Editable = False;
                    ApplicationArea = All;
                }
                field("NXT Customer Address 2"; Rec."NXT Customer Address 2")
                {
                    Editable = False;
                    ApplicationArea = All;
                }
                field("NXT Customer City"; Rec."NXT Customer City")
                {
                    Editable = False;
                    ApplicationArea = All;
                }
                field("NXT Customer Post Code"; Rec."NXT Customer Post Code")
                {
                    Editable = False;
                    ApplicationArea = All;
                }
                field("NXT Head Office"; Rec."NXT Head Office")
                {
                    Editable = False;
                    ApplicationArea = All;
                }
                field("NXT Branch Code"; Rec."NXT Branch Code")
                {
                    Editable = False;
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