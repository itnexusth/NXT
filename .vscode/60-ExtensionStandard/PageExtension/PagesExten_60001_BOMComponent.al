pageextension 60001 "NXT Assembly BOM" extends "Assembly BOM"
{
    layout
    {
        //## Modify Standard Field
        //## End Modify Standard Field


        //## Add field in Page
        addafter("Unit of Measure Code")
        {
            field("NXT Dissect Order Type"; Rec."NXT Dissect Order Type")
            {
                ApplicationArea = all;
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

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}