pageextension 60042 "NXT_Sales&ReceivablesSetup" extends "Sales & Receivables Setup"
{
    layout
    {
        addafter("BWK Sales RT Mandatory")
        {
            // field("BWK_OverShipment Qty"; Rec."BWK_OverShipment Qty")
            // {
            //     ApplicationArea = All;
            // }
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}