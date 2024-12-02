pageextension 60011 "NXT Purch. Invoice Subform" extends "Purch. Invoice Subform"
{
    layout
    {
        // Add changes to page layout here
        //Customize BW.WW 25-11-2024 WCB2411-0261
        addbefore("VAT Prod. Posting Group")
        {
            field("Gen. Prod. Posting Group Show"; Rec."Gen. Prod. Posting Group")
            {
                ApplicationArea = all;
            }
        }
        modify("Gen. Prod. Posting Group")
        {
            Visible = false;
        }
        //Customize BW.WW 25-11-2024 WCB2411-0261
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}