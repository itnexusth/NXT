page 63101 "NXT Production Activities"
{
    Caption = 'Activities';
    PageType = CardPart;
    RefreshOnActivate = true;
    SourceTable = "Sales Cue";

    layout
    {
        area(Content)
        {
            cuegroup(MasterSetup)
            {
                Caption = 'Master Setup';

                // field("Truck Master"; Rec."Truck Master")
                // {
                //     ApplicationArea = Suite;
                //     DrillDownPageId = "JRM Truck Master List";
                // }

            }
            cuegroup(WaitingShipment)
            {
                Caption = 'Waiting Shipment';

                // field("Sales Order"; Rec."Sales Order")
                // {
                //     ApplicationArea = All;
                //     DrillDownPageId = "JRM Make SO to Logistic";
                // }

            }
        }
    }

    actions
    {
        area(processing)
        {
            action("Set Up Cues")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Set Up Cues';
                Image = Setup;
                ToolTip = 'Set up the cues (status tiles) related to the role.';

                trigger OnAction()
                var
                    CueRecordRef: RecordRef;
                begin
                    CueRecordRef.GetTable(Rec);
                    CuesAndKpis.OpenCustomizePageForCurrentUser(CueRecordRef.Number);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Reset;
        if not Rec.Get then begin
            Rec.Init;
            Rec.Insert;
        end;

        // Rec.SetRespCenterFilter();
        // Rec.SetRange("Date Filter", 0D, WorkDate());
        // Rec.SetFilter("Date Filter2", '>=%1', WorkDate());
        // Rec.SetRange("User ID Filter", UserId());
        // Rec.SetFilter("Back Date Filter", '<%1', WorkDate);
    end;

    var
        CuesAndKpis: Codeunit "Cues And KPIs";
}