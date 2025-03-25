pageextension 60030 "NXT Posted Assembly Order" extends "Posted Assembly Order"
{
    layout
    {
        // Add changes to page layout here
        // modify(Lines)
        // {
        //     Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::Assembly;
        // }
        // addafter(Lines)
        // {
        //     part("Lines Pork Cha-Shu"; "NXT Assembly Pork Subform")
        //     {
        //         ApplicationArea = Assembly;
        //         Caption = 'Lines';
        //         SubPageLink = "Document Type" = field("Document Type"),
        //                       "Document No." = field("No.");
        //         UpdatePropagation = Both;
        //         Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu";
        //     }
        //     part("Lines Tumbling"; "NXT Assembly Tumbling Subform")
        //     {
        //         ApplicationArea = Assembly;
        //         Caption = 'Lines';
        //         SubPageLink = "Document Type" = field("Document Type"),
        //                       "Document No." = field("No.");
        //         UpdatePropagation = Both;
        //         Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
        //     }
        // }
        modify("Item No.")
        {
            trigger OnBeforeValidate()
            var
                Selected: Integer;
                Litem: Record Item;
            begin
                if Rec."NXT Production Type" = Rec."NXT Production Type"::" " then begin
                    Selected := Dialog.StrMenu('Assembly,Pork Cha-Shu,Sauce and Soup,Tumbling', 1, 'Please Specify Production Type');

                    case Selected of
                        1:
                            begin
                                Rec."NXT Production Type" := Rec."NXT Production Type"::Assembly;
                            end;
                        2:
                            begin
                                Rec."NXT Production Type" := Rec."NXT Production Type"::"Pork Cha-Shu";
                            end;
                        3:
                            begin
                                Rec."NXT Production Type" := Rec."NXT Production Type"::"Sauce and Soup";
                            end;
                        4:
                            begin
                                Rec."NXT Production Type" := Rec."NXT Production Type"::Tumbling;
                            end;
                        else begin
                            Rec."NXT Production Type" := Rec."NXT Production Type"::Assembly;
                        end;
                    end;

                    if Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling then begin
                        if Litem.Get(Rec."Item No.") then begin
                            Rec."NXT Tumb. Packing Yield(%)" := Litem."NXT Yield % Item Card";
                            Rec."NXT Tumb. Cost After Yield per Pack" := Rec."NXT Tumb. Cost per Pack" / Rec."NXT Tumb. Packing Yield(%)";
                        end;
                    end;
                    if Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu" then begin
                        if Rec."NXT Pork Material Total Weight" <> 0 then
                            Rec.Validate("NXT Pork Material Cost/kg", Rec."NXT Pork Material Cost Total Amt." / Rec."NXT Pork Material Total Weight");
                        if Rec."NXT Pork Material Total Weight" <> 0 then
                            Rec.Validate("NXT Pork Yield Before Packing(%)", Rec."NXT Pork Weight Before Packing(Kg)" / Rec."NXT Pork Material Total Weight");
                        if Rec."NXT Pork Weight Before Packing(Kg)" <> 0 then
                            Rec.Validate("NXT Pork Cost Before Packing", Rec."NXT Pork Material Cost Total Amt." / Rec."NXT Pork Weight Before Packing(Kg)");
                    end;
                end;
            end;
        }
        addafter("No.")
        {
            field("NXT Production Type"; Rec."NXT Production Type")
            {
                ApplicationArea = All;
            }

        }
        addafter(General)
        {
            group("Pork Cha-Shu")
            {
                //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0001
                Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu";
                group("Total Material RM")
                {
                    field("NXT RM Total Material Weight(Kg)"; Rec."NXT Total Material Weight(Kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT RM Total Material Cost"; Rec."NXT Total Material Cost")
                    {
                        ApplicationArea = all;
                    }
                    field("NXT RM Material Cost(B/kg)"; Rec."NXT Material Cost(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Total Material Beef")
                {
                    field("NXT Beef Total Material Weight(Kg)"; Rec."NXT Beef Total Material Weight(Kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Beef Material Cost(B/kg)"; Rec."NXT Beef Material Cost(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Beef Total Material Cost"; Rec."NXT Beef Total Material Cost")
                    {
                        ApplicationArea = all;
                    }
                    field("NXT Total After Weight Cut/Trim"; Rec."NXT Total after Weight Cut/Trim")
                    {
                        ApplicationArea = all;
                    }
                }
                group("Before")
                {
                    field("NXT Pork Material Cost Total Amt."; Rec."NXT Pork Material Cost Total Amt.")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Pork Material Total Weight"; Rec."NXT Pork Material Total Weight")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Pork Material Cost/Kg"; Rec."NXT Pork Material Cost/Kg")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Pork Weight After Packing Kg"; Rec."NXT Pork Weight Before Packing(Kg)")
                    {
                        ApplicationArea = All;
                        ShowMandatory = true;
                        StyleExpr = StytesPork;
                    }
                    field("NXT Pork Weight Before Packing(Pack)"; Rec."NXT Pork Weight Before Packing(Pack)")
                    {
                        ApplicationArea = All;
                    }

                    field("NXT Pork Yield Before Packing(%)"; Rec."NXT Pork Yield Before Packing(%)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Pork Cost Before Packing"; Rec."NXT Pork Cost Before Packing")
                    {
                        ApplicationArea = All;
                    }
                }
                group(After)
                {
                    field("NXT Pork Finish Goods After Packing(Pack)"; Rec."NXT Pork Finish Goods After Packing(Pack)")
                    {
                        ApplicationArea = All;
                        ShowMandatory = true;
                        StyleExpr = StytesPork;
                    }
                    field("NXT Pork Finish Goods After Packing(Kg)"; Rec."NXT Pork Finish Goods After Packing(Kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Pork Finish Goods Yield After Packing(%)"; Rec."NXT Pork Finish Goods Yield After Packing(%)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Pork Cost After Packing"; Rec."NXT Pork Cost After Packing")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Packing Cost")
                {
                    field("NXT Pork Total Packing(B/kg)"; Rec."NXT Pork Total Packing(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Pork Total Cost(B/kg)"; Rec."NXT Pork Total Cost(B/kg)")
                    {
                        ApplicationArea = all;
                    }
                }
                //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0001
            }
            group("Sauce soup")
            {
                //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0002
                Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup";
                group("Total Material")
                {
                    field("NXT Total Material Weight(Kg)"; Rec."NXT Total Material Weight(Kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Total Material Cost"; Rec."NXT Total Material Cost")
                    {
                        ApplicationArea = all;
                    }
                    field("NXT Material Cost(B/kg)"; Rec."NXT Material Cost(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Total After Boiling")
                {
                    field("NXT Soup Weight After Boiling(Kg)"; Rec."NXT Soup Weight After Boiling(Kg)")
                    {
                        ApplicationArea = All;
                        StyleExpr = StytesSoup;
                        ShowMandatory = true;
                    }

                    field("NXT Soup Yield After Boiling(%)"; Rec."NXT Soup Yield After Boiling(%)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Soup Cost After Boiling(B/Kg)"; Rec."NXT Soup Cost After Boiling(B/Kg)")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Total After Packing")
                {
                    field("NXT Soup Total Weight Before Packing(Kg)"; Rec."NXT Soup Total Weight Before Packing(Kg)")
                    {
                        ApplicationArea = All;
                        StyleExpr = StytesSoup;
                        ShowMandatory = true;
                    }
                    field("NXT Soup Total Weight Before Packing(Pack)"; Rec."NXT Soup Total Weight Before Packing(Pack)")
                    {
                        ApplicationArea = all;
                    }
                    field("NXT Soup Yield Before Packing(%)"; Rec."NXT Soup Yield Before Packing(%)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Soup Cost Before Packing"; Rec."NXT Soup Cost Before Packing")
                    {
                        ApplicationArea = All;
                    }
                }
                group(Pack)
                {
                    field("NXT Soup Amount Per Pack(Kg)"; Rec."NXT Soup Amount Per Pack(Kg)")
                    {
                        ApplicationArea = All;
                        StyleExpr = StytesSoup;
                        // ShowMandatory = true;
                        Editable = false;
                    }
                    field("NXT Soup Finish Goods After Packing(Pack)"; Rec."NXT Soup Finish Goods After Packing(Pack)")
                    {
                        ApplicationArea = All;
                        StyleExpr = StytesSoup;
                        ShowMandatory = true;
                    }
                    field("NXT Soup Finish Goods After Packing(Kg)"; Rec."NXT Soup Finish Goods After Packing(Kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Soup Average Weight par Pack"; Rec."NXT Soup Average Weight par Pack")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Soup Finish Goods Yield After Packing(%)"; Rec."NXT Soup Finish Goods Yield After Packing(%)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Soup Cost After Packing"; Rec."NXT Soup Cost After Packing")
                    {
                        ApplicationArea = All;
                    }
                }

                //Customize BW.WW LEK Wannarat 18-12-2024 ASB2412-0002
            }
            group("Tumbling")
            {
                //Customize BW.WW LEK Wannarat 18-12-2024 ASB2411-0512
                Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                group("Tumb. Total Material")
                {
                    Caption = 'Total Material';
                    field("NXT Tumb. Total Material Weight(Kg)"; Rec."NXT Total Material Weight(Kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Total Material Cost"; Rec."NXT Total Material Cost")
                    {
                        ApplicationArea = all;
                    }
                    field("NXT Tumb. Material Cost(B/kg)"; Rec."NXT Material Cost(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Tumb. Before")
                {
                    Caption = 'Before';
                    field("NXT Tumb. Total Weight Before Packing(Kg)"; Rec."NXT Tumb. Total Weight Before Packing(Kg)")
                    {
                        ApplicationArea = All;
                        StyleExpr = StytesTumbling;
                        ShowMandatory = true;
                    }
                    field("NXT Tumb. Total Weight Before Packing(Pack)"; Rec."NXT Tumb. Total Weight Before Packing(Pack)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Cost Before Packing"; Rec."NXT Tumb. Cost Before Packing")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Tumb. After")
                {
                    Caption = 'After';
                    field("NXT Tumb. Finish Goods After Packing(Pack)"; Rec."NXT Tumb. Finish Goods After Packing(Pack)")
                    {
                        ApplicationArea = All;
                        StyleExpr = StytesTumbling;
                        ShowMandatory = true;
                    }
                    field("NXT Tumb. Finish Goods After Packing(Kg)"; Rec."NXT Tumb. Finish Goods After Packing(Kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Finish Goods Yield After Packing(%)"; Rec."NXT Tumb. Finish Goods Yield After Packing(%)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Cost After Packing"; Rec."NXT Tumb. Cost After Packing")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Tumb. Packing Cost")
                {
                    Caption = 'Packing Cost';
                    field("NXT Tumb. Cost Finished(B/kg)"; Rec."NXT Tumb. Cost Finished(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Total Packing(B/kg)"; Rec."NXT Tumb. Total Packing(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Total Cost(B/kg)"; Rec."NXT Tumb. Total Cost(B/kg)")
                    {
                        ApplicationArea = All;
                    }
                }
                group("Finish Product / Pack")
                {
                    field("NXT Tumb. Cost per Pack"; Rec."NXT Tumb. Cost per Pack")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Packing Yield(%)"; Rec."NXT Tumb. Packing Yield(%)")
                    {
                        ApplicationArea = All;
                    }
                    field("NXT Tumb. Cost After Yield per Pack"; Rec."NXT Tumb. Cost After Yield per Pack")
                    {
                        ApplicationArea = All;
                    }
                }
                //Customize BW.WW LEK Wannarat 18-12-2024 ASB2411-0512
            }
        }
    }
    actions
    {
        addafter(Print)
        {
            action("NXT Tumbling Report")
            {
                ApplicationArea = all;
                Image = Report;
                Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling;
                trigger OnAction()
                var
                    AssemOrder: Record "Posted Assembly Header";
                begin
                    AssemOrder.Reset();
                    AssemOrder.SetFilter("NXT Production Type", '%1', Rec."NXT Production Type");
                    AssemOrder.SetFilter("No.", '%1', Rec."No.");
                    if AssemOrder.FindFirst() then begin
                        Report.Run(Report::"NXT Posted Tumbling Report", true, true, AssemOrder);
                    end;
                end;
            }
            action("NXT Pork Cha-Shu Report")
            {
                ApplicationArea = all;
                Image = Report;
                Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu";
                trigger OnAction()
                var
                    AssemOrder: Record "Posted Assembly Header";
                begin
                    AssemOrder.Reset();
                    AssemOrder.SetFilter("NXT Production Type", '%1', Rec."NXT Production Type");
                    AssemOrder.SetFilter("No.", '%1', Rec."No.");
                    if AssemOrder.FindFirst() then begin
                        Report.Run(Report::"NXT Posted Pork Cha-Shu Report", true, true, AssemOrder);
                    end;
                end;
            }
            action("NXT Sauce and Soup Report")
            {
                ApplicationArea = all;
                Image = Report;
                Visible = Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup";
                trigger OnAction()
                var
                    AssemOrder: Record "Posted Assembly Header";
                begin
                    AssemOrder.Reset();
                    AssemOrder.SetFilter("NXT Production Type", '%1', Rec."NXT Production Type");
                    AssemOrder.SetFilter("No.", '%1', Rec."No.");
                    if AssemOrder.FindFirst() then begin
                        Report.Run(Report::"NXT Posted Saurce Soup Report", true, true, AssemOrder);
                    end;
                end;
            }
        }

        addafter(Category_Category6)
        {
            actionref("NXT Tumbling Orders"; "NXT Tumbling Report")
            {
            }
            actionref("NXT Sauce and Soup Orders"; "NXT Sauce and Soup Report")
            {
            }
            actionref("NXT Pork Cha-Shu Orders"; "NXT Pork Cha-Shu Report")
            {
            }
        }
    }
    trigger OnAfterGetRecord()
    var
        myInt: Integer;
    begin
        if Rec."NXT Production Type" = Rec."NXT Production Type"::"Pork Cha-Shu" then
            StytesPork := 'Unfavorable';
        if Rec."NXT Production Type" = Rec."NXT Production Type"::Tumbling then
            StytesTumbling := 'Unfavorable';
        if Rec."NXT Production Type" = Rec."NXT Production Type"::"Sauce and Soup" then
            StytesSoup := 'Unfavorable';
    end;

    var
        StytesPork: text[100];
        StytesTumbling: text[100];
        StytesSoup: text[100];
}