pageextension 60005 "NXT Sales Invoice Subform" extends "Sales Invoice Subform"
{
    layout
    {
        // Customize...Edit By TP as 15-10-2024 ASB2410-0249
        addbefore(Type)
        {
            field("NXT Select to Report"; Rec."NXT Select to Report")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        // Customize...Edit By TP as 15-10-2024 ASB2410-0249
        addlast(processing)
        {
            action("Select All")
            {
                ApplicationArea = All;
                Caption = 'Select All';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = Approval;

                trigger OnAction()
                var
                    txtGetFilter: Text;
                    lsalesLine: Record "Sales Line";
                begin
                    // Get Filter
                    txtGetFilter := GetFilter;

                    lsalesLine.Reset();
                    lsalesLine.SetFilter("Document No.", '%1', Rec."Document No.");
                    lsalesLine.SetFilter("Document Type", '%1', Rec."Document Type");
                    lsalesLine.SetFilter("Line No.", txtGetFilter);
                    if lsalesLine.FindFirst() then begin
                        repeat
                            lsalesLine."NXT Select to Report" := true;
                            lsalesLine.Modify();
                        until lsalesLine.Next() = 0;
                    end;
                end;
            }

            action(ActionName)
            {
                ApplicationArea = All;
                Caption = 'Clear Selected All';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = ClearLog;

                trigger OnAction()
                var
                    txtGetFilter: Text;
                    lsalesLine: Record "Sales Line";
                begin
                    // Get Filter
                    txtGetFilter := GetFilter();

                    lsalesLine.Reset();
                    lsalesLine.SetFilter("Document No.", '%1', Rec."Document No.");
                    lsalesLine.SetFilter("Document Type", '%1', Rec."Document Type");
                    lsalesLine.SetFilter("Line No.", txtGetFilter);
                    if lsalesLine.FindFirst() then begin
                        repeat
                            lsalesLine."NXT Select to Report" := false;
                            lsalesLine.Modify();
                        until lsalesLine.Next() = 0;
                    end;

                end;
            }
        }
    }

    var
        myInt: Integer;

    procedure GetFilter(): Text
    var
        txtFilter: Text;
        RecRef: RecordRef;
        lGetsalesLine: Record "Sales Line";
        SelectionFilterManagement: Codeunit SelectionFilterManagement;
    begin
        lGetsalesLine := Rec;
        CurrPage.SetSelectionFilter(lGetsalesLine);
        RecRef.GetTable(lGetsalesLine);
        txtFilter := SelectionFilterManagement.GetSelectionFilter(RecRef, lGetsalesLine.FieldNo("Line No."));
        exit(txtFilter);
    end;
}