import streamlit as st
import time
import plotly.graph_objects as go

st.set_page_config(page_title="Bubble Sort Visualization", layout="wide")
st.title("🔵 Bubble Sort Visualization Dashboard")
st.write("Step-by-step visualization of Bubble Sort algorithm.")

# Input array
arr_input = st.text_input("Enter numbers separated by commas", "5,3,1,4,2")
try:
    arr = [int(x.strip()) for x in arr_input.split(",")]
except:
    st.error("Please enter valid integers separated by commas.")
    st.stop()

# Speed control
speed = st.slider("Visualization Speed (seconds per step)", 0.5, 5.0, 2.0, 0.5)

# Placeholder for live plot
plot_placeholder = st.empty()

# Global counter for unique keys
plot_counter = 0

def plot_array(arr, highlight=None, title=""):
    """Plot the array as a bar chart with optional highlighted bars."""
    global plot_counter
    colors = ["lightskyblue"] * len(arr)
    if highlight:
        for i in highlight:
            colors[i] = "crimson"

    fig = go.Figure(go.Bar(
        x=list(range(len(arr))),
        y=arr,
        marker_color=colors,
        text=arr,
        textposition='outside'
    ))
    fig.update_layout(
        yaxis=dict(range=[0, max(arr)+2]),
        xaxis=dict(title="Index"),
        yaxis_title="Value",
        title=title
    )

    # Use a globally unique key
    plot_placeholder.plotly_chart(fig, use_container_width=True, key=f"plot_{plot_counter}")
    plot_counter += 1

# Bubble Sort visualization
comparisons = 0
swaps = 0
n = len(arr)

for i in range(n-1):
    st.subheader(f"Pass {i+1}")
    for j in range(n-i-1):
        comparisons += 1
        st.write(f"Comparing arr[{j}]={arr[j]} and arr[{j+1}]={arr[j+1]}")
        plot_array(arr, highlight=[j, j+1], title=f"Pass {i+1}, Step {j+1}")
        time.sleep(speed)

        if arr[j] > arr[j+1]:
            arr[j], arr[j+1] = arr[j+1], arr[j]
            swaps += 1
            st.write(f"🔴 Swapped {arr[j+1]} and {arr[j]}")
            plot_array(arr, highlight=[j, j+1], title=f"Pass {i+1}, Step {j+1} (Swapped)")
            time.sleep(speed)
        else:
            st.write("✅ No swap needed")
            time.sleep(speed)

st.success("🎉 Sorting Completed!")
st.write(f"Total Comparisons: {comparisons}, Total Swaps: {swaps}")
plot_array(arr, highlight=[], title="Final Sorted Array")