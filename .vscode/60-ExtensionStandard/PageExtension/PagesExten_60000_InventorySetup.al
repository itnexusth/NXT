pageextension 60000 "NXT Inventory Setup" extends "Inventory Setup"
{
    Caption = 'Inventory Setup';
    layout
    {
        //## Modify Standard Field
        //## End Modify Standard Field


        //## Add field in Page
        addlast(Numbering)
        {
            field("NXT Dissect Order Series"; Rec."NXT Dissect Order Series")
            {
                ApplicationArea = all;
            }
        }

        addafter(Numbering)
        {
            group("NXT Dissect Order")
            {

                Caption = 'NXT Dissect Order';

                field("NXT Item Template Name"; Rec."NXT Item Template Name")
                {
                    ApplicationArea = all;
                }

                field("NXT Item Batch Name"; Rec."NXT Item Batch Name")
                {
                    ApplicationArea = all;
                }

                field("NXT Gen. Bus. Posting Group"; Rec."NXT Gen. Bus. Posting Group")
                {
                    ApplicationArea = all;
                }

            }
        }
        //## End Add field in Page


        //## New Sort Field 
        //## End New Sort Field 

        //## Modify action in Page
        //## End Modify action in Page

        //## Modify trigger in Page
        //## End Modify trigger in Page


    }
}