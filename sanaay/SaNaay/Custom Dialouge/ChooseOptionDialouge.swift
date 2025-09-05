//
//  ChooseOptionDialouge.swift
//  SaNaaY_D
//
//  Created by DEEPAK JAIN on 07/10/24.
//


import UIKit

class ChooseOptionDialouge: UIViewController {

    var int_selection = 0
    var delegate: delegate_selection_Action?
    @IBOutlet weak var view_main: UIView!
    @IBOutlet weak var lbl_title: UILabel!
    @IBOutlet weak var lbl_NaadiAssessment: UILabel!
    @IBOutlet weak var lbl_CompleteAssessment: UILabel!
    @IBOutlet weak var btn_NaadiAssessment: UIControl!
    @IBOutlet weak var btn_CompleteAssessment: UIControl!
        
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.setupData()
        self.view_main.transform = CGAffineTransform.init(scaleX: 0.001, y: 0.001)
        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.0)
        self.view.backgroundColor = .clear
        self.perform(#selector(show_animation), with: nil, afterDelay: 0.1)
    }
        
    func setupData() {
        
    }

    @objc func show_animation() {
        UIView.animate(withDuration: 0.5, delay: 0, options: UIView.AnimationOptions.curveEaseInOut, animations: {
            self.view_main.transform = .identity
            self.view.backgroundColor = UIColor.black.withAlphaComponent(0.6)
            self.view.layoutIfNeeded()
        }) { (success) in
        }
    }
        
    func clkToClose(_ is_Action: Bool) {
        UIView.animate(withDuration: 0.5, delay: 0, options: UIView.AnimationOptions.curveEaseInOut, animations: {
            self.view_main.transform = CGAffineTransform.init(scaleX: 0.001, y: 0.001)
            self.view.backgroundColor = UIColor.black.withAlphaComponent(0.0)
            self.view.layoutIfNeeded()
        }) { (success) in
            self.willMove(toParent: nil)
            self.view.removeFromSuperview()
            self.removeFromParent()
            
            if is_Action {
                if self.int_selection == 1 {
                    appDelegate.dic_patient_response?.assessment_mode = "naadi_assessment"
                    self.delegate?.aggravation_Action(true, aggravation_type: "naadi_assessment")
                }
                else {
                    appDelegate.dic_patient_response?.assessment_mode = "complete_assessment"
                    self.delegate?.aggravation_Action(true, aggravation_type: "complete_assessment")
                }
            }
        }
    }
          

    /*
     // MARK: - Navigation
     
     // In a storyboard-based application, you will often want to do a little preparation before navigation
     override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
     // Get the new view controller using segue.destination.
     // Pass the selected object to the new view controller.
     }
     */
        
    @IBAction func btn_NaadiAssessment_action(_ sender: UIControl) {
        self.int_selection = 1
        self.clkToClose(true)
    }
        
    @IBAction func btn_CompleteAssessment_action(_ sender: UIControl) {
        self.int_selection = 2
        self.clkToClose(true)
    }
        
        
    @IBAction func btn_close_action(_ sender: UIControl) {
        self.clkToClose(false)
    }

}

