//
//  AnswerTableViewController.swift
//  PeerlyV2
//
//  Created by Shayan Bhatti on 2024-07-29.
//

import UIKit
import Firebase
import FirebaseCore
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage
import SwiftKeychainWrapper
import Swift

class AnswerTableViewController: UITableViewController {

    var post: Post!
    var posts = [Post]()
    var currentCourseTarget: String!
    override func viewDidLoad() {
        super.viewDidLoad()
        getAnswers()

        // Uncomment the following line to preserve selection between presentations
        // self.clearsSelectionOnViewWillAppear = false

        // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
        // self.navigationItem.rightBarButtonItem = self.editButtonItem
    }
    
    override func viewWillAppear(_ animated: Bool) {
        getAnswers()
    }

    // MARK: - Table view data source
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
            switch segue.identifier {
            case "CreateAnswerPost"?:
                let destination = segue.destination as! AnswersPostViewController
                destination.respectivePostId = self.post.postKey
                destination.currentCourseTarget = self.currentCourseTarget
            default:
                return
            }
        }
    
    func getAnswers(){
        Database.database().reference().child("textPosts").child(post.postKey).child("answers").observeSingleEvent(of: .value) { (snapshot) in
            print(self.post.postKey)
                guard let snapshot = snapshot.children.allObjects as? [DataSnapshot] else { return }
                self.posts.removeAll()
                for data in snapshot.reversed() {
                    guard let postDict = data.value as? Dictionary<String, AnyObject> else {return}
                    let post = Post(postKey: data.key, postData: postDict)
                    self.posts.append(post)
                }
                self.tableView.reloadData()
            }
        }

    override func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        return posts.count
    }

    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "AnswerCell", for: indexPath) as? AnswerCell else {return UITableViewCell()}
        cell.makeCell(post: posts[indexPath.row])

        // Configure the cell...

        return cell
    }
    
    @IBAction func gotToAnswers(_ sender: AnyObject){
        
        
        performSegue(withIdentifier: "CreateAnswerPost", sender: nil)
    }
    

    /*
    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the specified item to be editable.
        return true
    }
    */

    /*
    // Override to support editing the table view.
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            // Delete the row from the data source
            tableView.deleteRows(at: [indexPath], with: .fade)
        } else if editingStyle == .insert {
            // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
        }    
    }
    */

    /*
    // Override to support rearranging the table view.
    override func tableView(_ tableView: UITableView, moveRowAt fromIndexPath: IndexPath, to: IndexPath) {

    }
    */

    /*
    // Override to support conditional rearranging of the table view.
    override func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the item to be re-orderable.
        return true
    }
    */

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
