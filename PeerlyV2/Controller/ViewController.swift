//
//  ViewController.swift
//  PeerlyV2
//
//  Created by Shayan Bhatti on 2024-07-14.
//

//Overview of File: this file is connected to the main login page, it takes the email and password and checks if they match those that exist in the google firebase server. If so, the user is taken to the app post feed as they are already a memeber.


//imported nessesary libraries
import UIKit
import Firebase
import FirebaseCore
import FirebaseFirestore
import FirebaseAuth
import SwiftKeychainWrapper
import Swift

class ViewController: UIViewController {
    
    // elements from the main storyboard are repersented by variables
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var errorDisplayField: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.hidesBackButton = true

        
    }
    override func viewDidAppear(_ animated: Bool) {
        //checks to see if the user's id is stored in the device, if so, go to app feed(user was already loged in)(more on this line 50)
        /*if let _ = KeychainWrapper.standard.string( forKey: "KEY_UID"){
           self.performSegue(withIdentifier: "peerlyAppFeed", sender: nil)
        }*/
    }
    
    //function checks if login button on the "welcome to peerly page is pressed
    @IBAction func loginButtonIsPressed(_ sender: Any) {
        //declares email and password as constants with the value of the text typed in their respective text fields
        let email = emailTextField.text
        let password = passwordTextField.text
        
        if email != "" && password != ""{//checks if email and and password are not empty strings
            //if so, run the authentication sign in function which checks if the email and password provided are registered in the google firebase server created for this project. Function found on the google firebase documentation:https://firebase.google.com/docs/auth/ios/password-auth?_gl=1*jjw2jy*_up*MQ..*_ga*NTc0MDQzMDQ4LjE3MjEwMDg0MTA.*_ga_CW55HF8NVT*MTcyMTAwODQxMC4xLjAuMTcyMTAwODQxMC4wLjAuMA..#swiftui_3
            Auth.auth().signIn(withEmail: email ?? "no credentials", password: password ?? "no credentials") { (user, error) in
                if error != nil{//checks if there is an error
                    //if so display specific error messege in the error display field
                    self.errorDisplayField.text = "*Email or Password Incorrect*"
                }else{
                    //otherwise perform the segue "peerlyAppFeed" so that user is now on the app feed screen
                    self.performSegue(withIdentifier: "peerlyAppFeed", sender: nil)
                    if let userUID = (user?.user.uid){
                        /*store the user's id in iphone device so that they do not need to login everytime they open the app. This swift keychain wrapper is found in the SwiftKeychainWrapper package found on https://github.com/jrendel/SwiftKeychainWrapper */
                        KeychainWrapper.standard.set((userUID), forKey: "KEY_UID")
                    }
                    
                }
            }
            
        }else{//if email and password are empty strings
            //display specific error messege in the error display field
            self.errorDisplayField.text = "*Please enter your credentials*"
        }
    }
}



